# Faheem Wolfram Test App — Feature 01: Scan & Solve

> **Agent task file.** Execute top-to-bottom. This is a **throwaway test harness**, not
> production. Simple layered structure (no MobX/modular/Clean Architecture). The goal
> is to validate the **Vision-LLM → Wolfram** pipeline for solving photographed problems.
> Full files only — no partial diffs, no `...` placeholders.

---

## 0. Critical facts the agent must respect

- **Wolfram accepts TEXT ONLY.** No image upload. No system prompt. No JSON-schema
  instruction. It is a computation engine with *no LLM layer*. Do not attempt to POST
  an image or instructions to Wolfram — it will fail.
- **Image understanding is done by a Vision LLM**, NOT Wolfram. The vision model:
  extracts the question, produces a terse English query, and detects "no learning
  content". Wolfram only solves the terse query.
- **Two direct calls from the app** (per chosen architecture):
  1. `Flutter → Claude vision` (extract + guard, returns JSON)
  2. `Flutter → Wolfram LLM API` (solve → steps + answer)
- **This is a test app**: AppID lives in the app (acceptable for a test harness only —
  NOT for production; flag in README).

---

## 1. Pipeline (what we are building)

```
┌──────────┐   image    ┌─────────────────┐  JSON{query,...}  ┌───────────────┐
│  Picker  │ ─────────► │  Vision LLM     │ ────────────────► │ Wolfram LLM   │
│ (cam/gal)│            │ extract+guard   │                   │ API (solve)   │
└──────────┘            └─────────────────┘                   └───────┬───────┘
                              │  no_content?                          │ steps+answer
                              ▼  yes → stop & show message            ▼
                        ┌───────────────────────────────────────────────────┐
                        │  Result screen: question · steps · answer · source │
                        └───────────────────────────────────────────────────┘
```

**Two failure exits before a result:**
- `no_learning_content: true` from vision → show "الصورة لا تحتوي على محتوى تعليمي".
- Wolfram `501` → show "تعذّر حل هذه المسألة" + show Wolfram's suggested inputs if present.

---

## 2. Project setup

### 2.1 Create project
```bash
flutter create faheem_wolfram_test
cd faheem_wolfram_test
```

### 2.2 `pubspec.yaml` dependencies
Add under `dependencies:` (keep existing flutter/cupertino lines):
```yaml
  http: ^1.2.0
  image_picker: ^1.1.2
```
Run:
```bash
flutter pub get
```

### 2.3 Platform permissions
**iOS** — `ios/Runner/Info.plist`, add inside the top-level `<dict>`:
```xml
	<key>NSCameraUsageDescription</key>
	<string>Used to photograph problems to solve.</string>
	<key>NSPhotoLibraryUsageDescription</key>
	<string>Used to pick problem images to solve.</string>
```
**Android** — `android/app/src/main/AndroidManifest.xml`, add above `<application>`:
```xml
    <uses-permission android:name="android.permission.CAMERA"/>
```

---

## 3. Folder layout (simple, flat — test app)

```
lib/
  main.dart
  config.dart                  # API base URLs + AppID + model name
  models/
    solve_result.dart          # parsed final result the UI renders
    extraction.dart            # vision LLM output (query, no_content, etc.)
  services/
    vision_service.dart        # image -> JSON (extract + guard)
    wolfram_service.dart       # terse query -> steps + answer (501 retry)
    solve_pipeline.dart        # orchestrates vision -> wolfram
  screens/
    home_screen.dart           # pick image, run, show state
    result_widgets.dart        # render result / rejected / error
```

---

## 4. Files to create (full contents)

### 4.1 `lib/config.dart`
```dart
class Config {
  // --- Wolfram ---
  // LLM API base. AppID passed as query param for the test app.
  static const String wolframBase = 'https://www.wolframalpha.com/api/v1/llm-api';
  static const String wolframAppId = 'REPLACE_WITH_YOUR_APPID'; // test only

  // --- Vision LLM (Claude via Anthropic API) ---
  static const String anthropicUrl = 'https://api.anthropic.com/v1/messages';
  static const String visionModel = 'claude-sonnet-4-6';
  // NOTE: API key handling depends on how you run this. For a local test build,
  // inject via --dart-define=ANTHROPIC_API_KEY=... and read with
  // String.fromEnvironment('ANTHROPIC_API_KEY'). Do NOT hardcode a real key.
  static const String anthropicApiKey =
      String.fromEnvironment('ANTHROPIC_API_KEY', defaultValue: '');
}
```

### 4.2 `lib/models/extraction.dart`
```dart
/// Output of the vision stage. The vision LLM is prompted to return EXACTLY this JSON.
class Extraction {
  final bool noLearningContent;
  final String questionText;   // human-readable question found in image (Arabic/English)
  final String wolframQuery;   // terse ENGLISH query for Wolfram (e.g. "solve x^2-5x+6=0")
  final String subjectGuess;   // optional: "math" | "physics" | "chemistry" | "" etc.

  Extraction({
    required this.noLearningContent,
    required this.questionText,
    required this.wolframQuery,
    required this.subjectGuess,
  });

  factory Extraction.fromJson(Map<String, dynamic> j) => Extraction(
        noLearningContent: j['no_learning_content'] == true,
        questionText: (j['question_text'] ?? '').toString(),
        wolframQuery: (j['wolfram_query'] ?? '').toString(),
        subjectGuess: (j['subject_guess'] ?? '').toString(),
      );
}
```

### 4.3 `lib/models/solve_result.dart`
```dart
/// Final object the UI renders.
enum SolveStatus { solved, noContent, error }

class SolveResult {
  final SolveStatus status;
  final String questionText;      // echoed question
  final String answer;            // primary result / answer line
  final List<String> steps;       // step-by-step lines (may be empty)
  final List<String> imageUrls;   // any plot/diagram URLs Wolfram returned
  final String sourceUrl;         // Wolfram website link
  final String message;           // for noContent / error states
  final List<String> suggestions; // Wolfram 501 suggested inputs, if any

  SolveResult({
    required this.status,
    this.questionText = '',
    this.answer = '',
    this.steps = const [],
    this.imageUrls = const [],
    this.sourceUrl = '',
    this.message = '',
    this.suggestions = const [],
  });
}
```

### 4.4 `lib/services/vision_service.dart`
```dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';
import '../models/extraction.dart';

/// Sends the image to Claude vision with a strict instruction to return ONLY JSON.
/// Wolfram is text-only, so ALL image understanding happens here.
class VisionService {
  // The instruction. We force terse-English Wolfram queries and a no-content guard.
  static const String _instruction = '''
You are an extraction step for a math/science tutoring app. Look at the image.

Return ONLY a single JSON object, no markdown, no prose, with this exact shape:
{
  "no_learning_content": <true|false>,
  "question_text": "<the problem exactly as it appears, original language>",
  "wolfram_query": "<a TERSE ENGLISH query for Wolfram|Alpha>",
  "subject_guess": "<math|physics|chemistry|biology|geography|other|>"
}

Rules:
- If the image has NO math/science learning problem (selfie, meme, random object,
  blank page), set "no_learning_content": true and leave other fields as "".
- "wolfram_query" MUST be terse keyword English with no pleasantries.
  GOOD: "solve x^2-5x+6=0"  ·  "integral of x^2"  ·  "area of circle radius 7 cm"
  BAD: "please solve this equation for me"
- Use exponent notation like 6*10^14, never 6e14.
- Translate Arabic problems into the terse English query, but keep the original
  Arabic in "question_text".
- Output JSON only. No backticks.
''';

  Future<Extraction> extract(String base64Image, String mediaType) async {
    final body = jsonEncode({
      'model': Config.visionModel,
      'max_tokens': 1000,
      'messages': [
        {
          'role': 'user',
          'content': [
            {
              'type': 'image',
              'source': {
                'type': 'base64',
                'media_type': mediaType, // e.g. "image/jpeg"
                'data': base64Image,
              },
            },
            {'type': 'text', 'text': _instruction},
          ],
        },
      ],
    });

    final res = await http.post(
      Uri.parse(Config.anthropicUrl),
      headers: {
        'content-type': 'application/json',
        'x-api-key': Config.anthropicApiKey,
        'anthropic-version': '2023-06-01',
      },
      body: body,
    );

    if (res.statusCode != 200) {
      throw Exception('Vision call failed: ${res.statusCode} ${res.body}');
    }

    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    // Concatenate all text blocks, then parse the JSON the model returned.
    final contentList = (decoded['content'] as List?) ?? const [];
    final text = contentList
        .where((b) => b is Map && b['type'] == 'text')
        .map((b) => (b as Map)['text']?.toString() ?? '')
        .join('\n')
        .trim();

    final clean = text.replaceAll('```json', '').replaceAll('```', '').trim();
    final jsonObj = jsonDecode(clean) as Map<String, dynamic>;
    return Extraction.fromJson(jsonObj);
  }
}
```

### 4.5 `lib/services/wolfram_service.dart`
```dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';

/// Result of a raw Wolfram call.
class WolframRaw {
  final bool ok;
  final String text;              // full LLM-API text body
  final List<String> suggestions; // suggested inputs if 501
  WolframRaw({required this.ok, required this.text, this.suggestions = const []});
}

/// Calls the Wolfram LLM API (text-only). Handles 501 (uninterpretable input),
/// which may include suggested inputs in the body.
class WolframService {
  Future<WolframRaw> query(String terseEnglish) async {
    final uri = Uri.parse(Config.wolframBase).replace(queryParameters: {
      'appid': Config.wolframAppId,
      'input': terseEnglish,
      'maxchars': '6800',
    });

    final res = await http.get(uri);

    if (res.statusCode == 200) {
      return WolframRaw(ok: true, text: res.body);
    }

    if (res.statusCode == 501) {
      // Body may contain suggested alternative inputs. Surface them.
      final lines = res.body
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toList();
      return WolframRaw(ok: false, text: res.body, suggestions: lines);
    }

    // 400 (missing input) / 403 (bad appid) / others
    throw Exception('Wolfram error: ${res.statusCode} ${res.body}');
  }
}
```

> **Parsing note for the agent:** the LLM API returns *plain text* (not JSON) shaped as
> labeled blocks: `Query:`, `Input interpretation:`, `Result:`, `Images:` (with
> `image: <url>` lines), and a final `Wolfram|Alpha website result ... <url>`.
> The parser below extracts those sections heuristically. Step-by-step text appears
> inline in the Result/“Possible intermediate steps” block when available. Do not
> expect rigid JSON — split on the labels.

### 4.6 `lib/services/solve_pipeline.dart`
```dart
import '../models/extraction.dart';
import '../models/solve_result.dart';
import 'vision_service.dart';
import 'wolfram_service.dart';

/// Orchestrates: image -> vision JSON -> (guard) -> Wolfram -> SolveResult.
class SolvePipeline {
  final VisionService vision;
  final WolframService wolfram;
  SolvePipeline({required this.vision, required this.wolfram});

  Future<SolveResult> run(String base64Image, String mediaType) async {
    // 1) Vision extraction
    final Extraction ex;
    try {
      ex = await vision.extract(base64Image, mediaType);
    } catch (e) {
      return SolveResult(
        status: SolveStatus.error,
        message: 'تعذّر قراءة الصورة. حاول مرة أخرى.\n($e)',
      );
    }

    // 2) No-learning-content guard (the requested exit)
    if (ex.noLearningContent || ex.wolframQuery.trim().isEmpty) {
      return SolveResult(
        status: SolveStatus.noContent,
        message: 'هذه الصورة لا تحتوي على محتوى تعليمي.',
      );
    }

    // 3) Wolfram solve
    final WolframRaw raw;
    try {
      raw = await wolfram.query(ex.wolframQuery);
    } catch (e) {
      return SolveResult(
        status: SolveStatus.error,
        questionText: ex.questionText,
        message: 'تعذّر الاتصال بمحرك الحل.\n($e)',
      );
    }

    if (!raw.ok) {
      return SolveResult(
        status: SolveStatus.error,
        questionText: ex.questionText,
        message: 'تعذّر حل هذه المسألة بالصيغة الحالية.',
        suggestions: raw.suggestions,
      );
    }

    // 4) Parse the plain-text LLM-API body into fields
    final parsed = _parseWolfram(raw.text);
    return SolveResult(
      status: SolveStatus.solved,
      questionText: ex.questionText.isNotEmpty ? ex.questionText : parsed.query,
      answer: parsed.result,
      steps: parsed.steps,
      imageUrls: parsed.images,
      sourceUrl: parsed.sourceUrl,
    );
  }

  _Parsed _parseWolfram(String body) {
    final lines = body.split('\n');
    String query = '';
    String result = '';
    String sourceUrl = '';
    final images = <String>[];
    final steps = <String>[];

    String currentLabel = '';
    final buffer = <String, List<String>>{};

    for (final rawLine in lines) {
      final line = rawLine.trimRight();
      final labelMatch = RegExp(r'^([A-Za-z][A-Za-z |/]+):\s*$').firstMatch(line.trim());
      if (labelMatch != null) {
        currentLabel = labelMatch.group(1)!.trim();
        buffer.putIfAbsent(currentLabel, () => []);
        continue;
      }
      // inline "image: <url>"
      final imgMatch = RegExp(r'image:\s*(\S+)').firstMatch(line);
      if (imgMatch != null) {
        images.add(imgMatch.group(1)!);
        continue;
      }
      // website link
      final urlMatch = RegExp(r'https?://www\.wolframalpha\.com/input\S*').firstMatch(line);
      if (urlMatch != null) {
        sourceUrl = urlMatch.group(0)!;
      }
      if (currentLabel.isNotEmpty && line.trim().isNotEmpty) {
        buffer[currentLabel]!.add(line.trim());
      }
    }

    query = (buffer['Query'] ?? const []).join(' ').replaceAll('"', '').trim();
    result = (buffer['Result'] ?? const []).join('\n').trim();

    // Step-by-step: Wolfram labels vary; collect anything that looks like steps.
    for (final key in buffer.keys) {
      if (key.toLowerCase().contains('step')) {
        steps.addAll(buffer[key]!);
      }
    }
    // Fallback: if Result has multiple lines, treat them as ordered steps.
    if (steps.isEmpty && result.contains('\n')) {
      steps.addAll(result.split('\n').where((l) => l.trim().isNotEmpty));
    }

    return _Parsed(
      query: query,
      result: result,
      steps: steps,
      images: images,
      sourceUrl: sourceUrl,
    );
  }
}

class _Parsed {
  final String query;
  final String result;
  final List<String> steps;
  final List<String> images;
  final String sourceUrl;
  _Parsed({
    required this.query,
    required this.result,
    required this.steps,
    required this.images,
    required this.sourceUrl,
  });
}
```

> **To get explicit step-by-step**, the terse query can be prefixed with `"step by step "`
> (e.g. `"step by step solve x^2-5x+6=0"`). Add this in `VisionService` instruction OR in
> the pipeline before calling Wolfram. Keep it simple: in `solve_pipeline.run`, change the
> Wolfram call to `wolfram.query('step by step ${ex.wolframQuery}')` if you want steps by
> default. Test both; some queries return cleaner results without the prefix.

### 4.7 `lib/screens/result_widgets.dart`
```dart
import 'package:flutter/material.dart';
import '../models/solve_result.dart';

class ResultView extends StatelessWidget {
  final SolveResult result;
  const ResultView({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    switch (result.status) {
      case SolveStatus.noContent:
        return _MessageCard(
          icon: Icons.image_not_supported_outlined,
          title: 'لا يوجد محتوى تعليمي',
          body: result.message,
          color: Colors.orange,
        );
      case SolveStatus.error:
        return _MessageCard(
          icon: Icons.error_outline,
          title: 'تعذّر الحل',
          body: result.message +
              (result.suggestions.isNotEmpty
                  ? '\n\nاقتراحات:\n- ${result.suggestions.take(5).join('\n- ')}'
                  : ''),
          color: Colors.red,
        );
      case SolveStatus.solved:
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (result.questionText.isNotEmpty) ...[
                const Text('السؤال',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(result.questionText),
                const Divider(height: 24),
              ],
              const Text('الإجابة',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 4),
              SelectableText(result.answer.isEmpty ? '—' : result.answer),
              if (result.steps.isNotEmpty) ...[
                const Divider(height: 24),
                const Text('خطوات الحل',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                ...result.steps.asMap().entries.map(
                      (e) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text('${e.key + 1}. ${e.value}'),
                      ),
                    ),
              ],
              if (result.imageUrls.isNotEmpty) ...[
                const Divider(height: 24),
                const Text('رسوم',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                ...result.imageUrls.map(
                  (u) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Image.network(u, errorBuilder: (_, __, ___) =>
                        const Text('(تعذّر تحميل الصورة)')),
                  ),
                ),
              ],
              if (result.sourceUrl.isNotEmpty) ...[
                const Divider(height: 24),
                Text('المصدر: ${result.sourceUrl}',
                    style: const TextStyle(color: Colors.blue, fontSize: 12)),
              ],
            ],
          ),
        );
    }
  }
}

class _MessageCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final Color color;
  const _MessageCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: color),
            const SizedBox(height: 12),
            Text(title,
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 8),
            Text(body, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
```

### 4.8 `lib/screens/home_screen.dart`
```dart
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/solve_result.dart';
import '../services/vision_service.dart';
import '../services/wolfram_service.dart';
import '../services/solve_pipeline.dart';
import 'result_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _picker = ImagePicker();
  final _pipeline = SolvePipeline(
    vision: VisionService(),
    wolfram: WolframService(),
  );

  File? _image;
  bool _loading = false;
  String _stage = '';
  SolveResult? _result;

  Future<void> _pick(ImageSource source) async {
    final x = await _picker.pickImage(source: source, imageQuality: 90);
    if (x == null) return;
    setState(() {
      _image = File(x.path);
      _result = null;
    });
  }

  Future<void> _solve() async {
    if (_image == null) return;
    setState(() {
      _loading = true;
      _stage = 'يقرأ الصورة…';
      _result = null;
    });

    final bytes = await _image!.readAsBytes();
    final b64 = base64Encode(bytes);
    final mediaType =
        _image!.path.toLowerCase().endsWith('.png') ? 'image/png' : 'image/jpeg';

    setState(() => _stage = 'يحل المسألة…');
    final res = await _pipeline.run(b64, mediaType);

    setState(() {
      _loading = false;
      _result = res;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan & Solve — Wolfram Test')),
      body: Column(
        children: [
          if (_image != null)
            SizedBox(height: 200, child: Image.file(_image!, fit: BoxFit.contain)),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _pick(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('كاميرا'),
                ),
                ElevatedButton.icon(
                  onPressed: () => _pick(ImageSource.gallery),
                  icon: const Icon(Icons.photo),
                  label: const Text('معرض'),
                ),
                ElevatedButton.icon(
                  onPressed: (_image == null || _loading) ? null : _solve,
                  icon: const Icon(Icons.bolt),
                  label: const Text('حل'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _loading
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 12),
                        Text(_stage),
                      ],
                    ),
                  )
                : (_result == null
                    ? const Center(child: Text('اختر صورة ثم اضغط حل'))
                    : ResultView(result: _result!)),
          ),
        ],
      ),
    );
  }
}
```

### 4.9 `lib/main.dart`
```dart
import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() => runApp(const FaheemWolframTestApp());

class FaheemWolframTestApp extends StatelessWidget {
  const FaheemWolframTestApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Faheem Wolfram Test',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      // Force RTL so Arabic UI lays out correctly.
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const HomeScreen(),
    );
  }
}
```

---

## 5. Run

```bash
# Wolfram AppID: paste into lib/config.dart (wolframAppId).
# Anthropic key: pass at runtime, do not hardcode.
flutter run --dart-define=ANTHROPIC_API_KEY=sk-ant-xxxxx
```

---

## 6. Test matrix (what to verify)

| # | Input image | Expected status | Expected behavior |
|---|-------------|-----------------|-------------------|
| 1 | Clear quadratic `x²-5x+6=0` | `solved` | answer `x=2, x=3` + steps |
| 2 | Arabic worded math ("احسب مساحة دائرة نق=٧") | `solved` | terse EN query built, area returned |
| 3 | Physics: "speed of light" written on paper | `solved` | constant returned |
| 4 | Selfie / random object | `noContent` | "لا يوجد محتوى تعليمي" |
| 5 | Blank page | `noContent` | guard fires |
| 6 | Gibberish equation | `error` (501) | shows Wolfram suggestions |
| 7 | No network | `error` | connection message + retry |

---

## 7. Known limits (write into README)

- **AppID in-app is test-only.** Production must proxy through the Brain backend so the
  AppID is never shipped to clients.
- **English-only Wolfram.** Arabic is translated to terse English by the vision step;
  weird translations cause weird solves — log `wolfram_query` for every run.
- **Plain-text parsing is heuristic.** The LLM API returns labeled text, not strict JSON.
  The parser splits on labels; some pod layouts may need parser tweaks. Log raw bodies.
- **No streaming.** Matches the real Solve feature (it isn't streamed either).
- **Step-by-step availability varies** by query and Wolfram plan; absent steps fall back
  to the multi-line Result.

---

## 8. Definition of done

- [ ] App builds and runs on a device/emulator.
- [ ] Camera + gallery pick work with permissions granted.
- [ ] A clean equation photo returns answer + steps.
- [ ] An Arabic worded problem returns a correct answer.
- [ ] A non-educational image returns the "no learning content" message.
- [ ] A 501 shows suggestions instead of crashing.
- [ ] Every run logs: `wolfram_query`, Wolfram HTTP status, raw body length.
