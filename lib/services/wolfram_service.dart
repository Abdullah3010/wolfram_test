import 'dart:convert';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;
import '../config.dart';

/// Structured result parsed from the Wolfram Full Results API (`output=json`).
class WolframResult {
  final bool ok;
  final String query;           // "Input interpretation" text (how Wolfram read it)
  final String answer;          // primary result pod text
  final List<String> steps;     // full step-by-step solution, if the AppID allows it
  final List<String> imageUrls; // plot / diagram image URLs
  final String sourceUrl;       // wolframalpha.com website link for the query
  final List<String> suggestions; // didyoumeans / tips on failure

  WolframResult({
    required this.ok,
    this.query = '',
    this.answer = '',
    this.steps = const [],
    this.imageUrls = const [],
    this.sourceUrl = '',
    this.suggestions = const [],
  });
}

/// Calls the Wolfram **Full Results API** with `output=json` and parses the
/// structured pod JSON. When the response advertises a step-by-step solution
/// (`sbsallowed` + a `stepbystep` pod state), a second call fetches the full
/// worked steps.
class WolframService {
  /// Injectable HTTP client so tests can supply a MockClient.
  final http.Client _client;
  WolframService({http.Client? client}) : _client = client ?? http.Client();

  Future<http.Response> _get(Map<String, dynamic> params) {
    final uri = Uri.parse(Config.wolframBase).replace(queryParameters: params);
    return _client.get(uri);
  }

  Future<WolframResult> query(String input) async {
    final res = await _get({
      'appid': Config.wolframAppId,
      'input': input,
      'output': 'json',
      'format': 'plaintext,image',
    });

    developer.log('query="$input"', name: 'wolfram');
    // Required by the test plan: log every run's HTTP status + raw body length.
    developer.log('status=${res.statusCode} bodyLen=${res.body.length}',
        name: 'wolfram');

    // 403 = bad/disabled appid, 400 = missing input, others = transport errors.
    if (res.statusCode != 200) {
      throw Exception('Wolfram error: ${res.statusCode} ${res.body}');
    }

    final Map<String, dynamic> qr =
        (jsonDecode(res.body) as Map<String, dynamic>)['queryresult']
                as Map<String, dynamic>? ??
            const {};

    final sourceUrl =
        Uri.https('www.wolframalpha.com', '/input', {'i': input}).toString();

    // The API returns HTTP 200 even when it can't interpret the input;
    // `success: false` is the real "could not understand" signal.
    if (qr['success'] != true) {
      return WolframResult(
        ok: false,
        sourceUrl: sourceUrl,
        suggestions: _suggestions(qr),
      );
    }

    final pods = (qr['pods'] as List?) ?? const [];

    String inputInterp = '';
    String answer = '';
    final images = <String>[];
    String? sbsPodId; // pod that exposes a step-by-step state
    String? sbsStateInput; // e.g. "Result__Step-by-step solution"

    for (final p in pods.whereType<Map>()) {
      final id = (p['id'] ?? '').toString();
      final isPrimary = p['primary'] == true;
      final subpods = (p['subpods'] as List?) ?? const [];

      final texts = <String>[];
      for (final sp in subpods.whereType<Map>()) {
        final raw = (sp['plaintext'] ?? '').toString();
        final t = raw.trim();
        if (t.isNotEmpty) texts.add(t);
        // Collect plot/diagram/histogram/tree images (and pure-image pods);
        // skip the typeset input grid and typeset answer images.
        final img = sp['img'];
        if (img is Map && id != 'Input' && _isVisualImage(img, raw)) {
          final src = (img['src'] ?? '').toString();
          if (src.isNotEmpty) images.add(src);
        }
      }

      if (id == 'Input') {
        inputInterp = texts.join('\n');
      } else if (isPrimary && answer.isEmpty) {
        answer = texts.join('\n');
      }

      // Detect an available step-by-step state on this pod.
      if (sbsStateInput == null) {
        for (final s in (p['states'] as List?)?.whereType<Map>() ??
            const <Map>[]) {
          if (s['stepbystep'] == true && s['input'] != null) {
            sbsPodId = id;
            sbsStateInput = s['input'].toString();
            break;
          }
        }
      }
    }

    // Fallback: if no pod was flagged primary, take the first non-Input pod text.
    if (answer.isEmpty) {
      for (final p in pods.whereType<Map>()) {
        if ((p['id'] ?? '').toString() == 'Input') continue;
        final subpods = (p['subpods'] as List?) ?? const [];
        final texts = subpods
            .whereType<Map>()
            .map((sp) => (sp['plaintext'] ?? '').toString().trim())
            .where((t) => t.isNotEmpty)
            .toList();
        if (texts.isNotEmpty) {
          answer = texts.join('\n');
          break;
        }
      }
    }

    // Fetch the full worked solution in a second call, when available.
    var steps = const <String>[];
    if (qr['sbsallowed'] == true && sbsPodId != null && sbsStateInput != null) {
      try {
        steps = await _fetchSteps(input, sbsPodId, sbsStateInput);
      } catch (e) {
        developer.log('steps fetch failed: $e', name: 'wolfram');
      }
    }

    return WolframResult(
      ok: true,
      query: inputInterp,
      answer: answer,
      steps: steps,
      imageUrls: images,
      sourceUrl: sourceUrl,
    );
  }

  /// Second call: expand the step-by-step pod fully by chaining its
  /// "Step-by-step solution" and "Show all steps" states.
  Future<List<String>> _fetchSteps(
      String input, String podId, String sbsStateInput) async {
    final res = await _get({
      'appid': Config.wolframAppId,
      'input': input,
      'output': 'json',
      'format': 'plaintext',
      'includepodid': podId,
      // Multiple podstate values are applied in order.
      'podstate': [sbsStateInput, '${podId}__Show all steps'],
    });

    developer.log('steps status=${res.statusCode} bodyLen=${res.body.length}',
        name: 'wolfram');
    if (res.statusCode != 200) return const [];

    final Map<String, dynamic> qr =
        (jsonDecode(res.body) as Map<String, dynamic>)['queryresult']
                as Map<String, dynamic>? ??
            const {};

    final out = <String>[];
    for (final p in (qr['pods'] as List?)?.whereType<Map>() ?? const <Map>[]) {
      for (final sp
          in (p['subpods'] as List?)?.whereType<Map>() ?? const <Map>[]) {
        final t = _cleanStep((sp['plaintext'] ?? '').toString());
        if (t.isNotEmpty) out.add(t);
      }
    }
    return out;
  }

  /// Step plaintext uses `|` as a layout delimiter (e.g. "Hint: | Factor…",
  /// "Answer: | … | x = 3"). Strip those so steps read cleanly.
  String _cleanStep(String s) {
    final lines = s.split('\n').map((l) {
      var t = l.replaceFirst(RegExp(r'^\s*\|\s*'), ''); // leading delimiter
      t = t.replaceAll(' | ', ' '); // inline delimiters
      return t.trim();
    }).where((l) => l.isNotEmpty);
    return lines.join('\n');
  }

  /// A subpod is "visual" when its image is a plot/graph/histogram/etc. (per the
  /// image `type`), or when it has no plaintext at all (a pure-image pod such as
  /// a probability tree). Titles are unreliable, so we key off `img.type`.
  bool _isVisualImage(Map img, String plaintext) {
    final type = (img['type'] ?? '').toString().toLowerCase();
    const visualTypes = ['plot', 'histogram', 'graph', 'diagram', 'chart'];
    if (visualTypes.any(type.contains)) return true;
    return plaintext.trim().isEmpty;
  }

  /// `didyoumeans` and `tips` may each be a single object or a list of objects.
  List<String> _suggestions(Map qr) {
    final out = <String>[];
    void collect(dynamic node, String key) {
      if (node is Map && node[key] != null) out.add(node[key].toString());
      if (node is List) {
        for (final e in node) {
          if (e is Map && e[key] != null) out.add(e[key].toString());
        }
      }
    }

    collect(qr['didyoumeans'], 'val');
    collect(qr['tips'], 'text');
    return out;
  }
}
