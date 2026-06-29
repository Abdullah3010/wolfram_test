import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import '../services/wolfram_api.dart';
import '../widgets/service_scaffold.dart';

/// Shared API client for the lightweight services.
final WolframApi _api = WolframApi();

// ── PANEL 2 — LLM API ──
class LlmScreen extends StatelessWidget {
  const LlmScreen({super.key});
  @override
  Widget build(BuildContext context) => ServiceScaffold(
        title: 'واجهة الذكاء الاصطناعي — LLM',
        description:
            'ملخّص نصي مختصر مُهيّأ لنماذج الذكاء الاصطناعي، مع روابط صور.',
        initialQuery: '10 densest elemental metals',
        onRun: (q) async => _LlmResult(text: await _api.llm(q)),
      );
}

class _LlmResult extends StatelessWidget {
  final String text;
  const _LlmResult({required this.text});
  @override
  Widget build(BuildContext context) {
    final imgs = RegExp(r'https?://\S+?\.(?:png|gif|jpe?g)', caseSensitive: false)
        .allMatches(text)
        .map((m) => m.group(0)!)
        .toList();
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(text),
          for (final u in imgs)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Image.network(u,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink()),
            ),
        ],
      ),
    );
  }
}

// ── PANEL 3 — Simple API (image) ──
class SimpleScreen extends StatelessWidget {
  const SimpleScreen({super.key});
  @override
  Widget build(BuildContext context) => ServiceScaffold(
        title: 'الصورة المبسّطة — Simple',
        description: 'صورة واحدة لصفحة نتيجة Wolfram كاملة (رسوم ومعادلات).',
        initialQuery: 'plot sin(x) from -2pi to 2pi',
        onRun: (q) async {
          final bytes = await _api.simpleImage(q);
          return InteractiveViewer(
            child: Image.memory(Uint8List.fromList(bytes)),
          );
        },
      );
}

// ── PANEL 4 — Short Answers API ──
class ShortAnswersScreen extends StatelessWidget {
  const ShortAnswersScreen({super.key});
  @override
  Widget build(BuildContext context) => ServiceScaffold(
        title: 'إجابات قصيرة — Short Answers',
        description: 'سطر واحد بالإجابة المباشرة.',
        initialQuery: 'distance from earth to moon',
        onRun: (q) async {
          final t = await _api.shortAnswer(q);
          return Directionality(
            textDirection: TextDirection.ltr,
            child: SelectableText(t,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          );
        },
      );
}

// ── PANEL 5 — Spoken Results API (text + TTS) ──
class SpokenScreen extends StatelessWidget {
  const SpokenScreen({super.key});
  @override
  Widget build(BuildContext context) => ServiceScaffold(
        title: 'نتائج منطوقة — Spoken',
        description:
            'جملة كاملة مهيّأة للنطق. اضغط الزر لسماعها (نطق داخل التطبيق).',
        initialQuery: 'how far is Los Angeles from New York',
        onRun: (q) async => _SpokenResult(text: await _api.spoken(q)),
      );
}

class _SpokenResult extends StatefulWidget {
  final String text;
  const _SpokenResult({required this.text});
  @override
  State<_SpokenResult> createState() => _SpokenResultState();
}

class _SpokenResultState extends State<_SpokenResult> {
  final FlutterTts _tts = FlutterTts();

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  Future<void> _speak() async {
    await _tts.setLanguage('en-US');
    await _tts.stop();
    await _tts.speak(widget.text);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(widget.text, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 14),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.icon(
              onPressed: _speak,
              icon: const Icon(Icons.volume_up),
              label: const Text('نطق'),
            ),
          ),
        ],
      ),
    );
  }
}

// ── PANEL 6 — Fast Query Recognizer API ──
class RecognizerScreen extends StatelessWidget {
  const RecognizerScreen({super.key});
  @override
  Widget build(BuildContext context) => ServiceScaffold(
        title: 'مُصنّف الطلبات — Query Recognizer',
        description: 'يقرّر بسرعة إن كان Wolfram يستطيع الإجابة، مع التصنيف والثقة.',
        initialQuery: 'France',
        onRun: (q) async {
          final r = await _api.recognize(q);
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                avatar: Icon(r.accepted ? Icons.check : Icons.close,
                    color: r.accepted ? Colors.green : Colors.red, size: 18),
                label: Text(r.accepted ? 'مقبول' : 'غير مقبول'),
              ),
              if (r.domain.isNotEmpty) Chip(label: Text('المجال: ${r.domain}')),
              if (r.score.isNotEmpty) Chip(label: Text('الثقة: ${r.score}')),
              if (r.timing.isNotEmpty) Chip(label: Text('${r.timing} ms')),
              if (r.summaryPath != null)
                Chip(label: Text('مسار الملخّص: ${r.summaryPath}')),
            ],
          );
        },
      );
}

// ── PANEL 7 — Summary Boxes API (HTML card) ──
class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key});
  @override
  Widget build(BuildContext context) => ServiceScaffold(
        title: 'صناديق الملخّص — Summary Boxes',
        description: 'بطاقة حقائق منسّقة عن كيان معروف (دولة، عنصر، مدينة).',
        initialQuery: 'France',
        onRun: (q) async {
          final s = await _api.summary(q);
          return Directionality(
            textDirection: TextDirection.ltr,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: DefaultTextStyle(
                style: const TextStyle(color: Colors.black87, fontSize: 14),
                child: HtmlWidget(s.html),
              ),
            ),
          );
        },
      );
}

// ── PANEL 8 — Instant Calculators API (interactive RAID-array preset) ──
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});
  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _level = 'RAID6';
  final _disks = TextEditingController(text: '4');
  bool _loading = false;
  Widget? _result;
  String? _error;

  static const _levels = ['RAID0', 'RAID1', 'RAID5', 'RAID6', 'RAID10'];

  @override
  void dispose() {
    _disks.dispose();
    super.dispose();
  }

  Future<void> _compute() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
      _result = null;
    });
    try {
      // Documented assumption tokens for the RAID-array calculator.
      final assumptions = [
        'FSelect_**RAIDArray-',
        '*FP.RAIDArray.RAIDLevel-_$_level',
        '*F.RAIDArray.disks-_${_disks.text.trim()}',
      ];
      final pods =
          await _api.fullResultsPods('RAID array', assumptions: assumptions);
      setState(() => _result = PodsView(pods: pods));
    } on Object catch (e) {
      setState(() => _error = '$e');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الحاسبات الفورية — Instant Calculators')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('نموذج تفاعلي يحسب صيغة. مثال: سعة مصفوفة RAID — '
                'اختر المستوى وعدد الأقراص ثم احسب.',
                style: TextStyle(color: Theme.of(context).colorScheme.outline)),
            const SizedBox(height: 14),
            Row(
              children: [
                DropdownButton<String>(
                  value: _level,
                  items: [
                    for (final l in _levels)
                      DropdownMenuItem(value: l, child: Text(l)),
                  ],
                  onChanged: (v) => setState(() => _level = v ?? _level),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 90,
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: TextField(
                      controller: _disks,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'الأقراص',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: _loading ? null : _compute,
                  child: const Text('احسب'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: _loading
                    ? const Padding(
                        padding: EdgeInsets.only(top: 24),
                        child: Center(child: CircularProgressIndicator()))
                    : _error != null
                        ? ErrorBlock(message: _error!)
                        : _result ?? const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
