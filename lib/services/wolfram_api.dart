import 'dart:convert';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;
import '../config.dart';
import '../models/service_models.dart';

/// Client for the seven "lightweight" Wolfram services (the Full Results chat
/// keeps its own tuned client in wolfram_service.dart). Each method maps to one
/// documented endpoint — see docs/wolfram-api-research.md.
///
/// NOTE: a mobile app calls Wolfram directly (no CORS, unlike a browser) with the
/// AppID attached. In production the call should be proxied so the key isn't shipped.
class WolframApi {
  /// Injectable HTTP client so tests can supply a MockClient.
  final http.Client _client;
  WolframApi({http.Client? client}) : _client = client ?? http.Client();

  String get _appId => Config.wolframAppId;

  Uri _uri(String base, Map<String, String> params) =>
      Uri.parse(base).replace(queryParameters: {'appid': _appId, ...params});

  void _log(String tag, http.Response r) => developer.log(
      'status=${r.statusCode} bodyLen=${r.body.length}',
      name: 'wolfram.$tag');

  /// Friendly Arabic message for a non-200 status (501 = couldn't interpret).
  WolframException _err(int status) {
    if (status == 501) {
      return const WolframException(
          'تعذّر تفسير هذا الطلب. قد يكون غير مدعوم أو بلغة لا يفهمها المحرك '
          '(مثل العربية). جرّب صياغة إنجليزية.');
    }
    if (status == 400) return const WolframException('الرجاء إدخال نص الطلب.');
    if (status == 403 || status == 401) {
      return const WolframException('تم رفض الطلب — تحقّق من صحة الـ AppID.');
    }
    return WolframException('استجابة غير متوقعة من Wolfram (HTTP $status).');
  }

  // ── PANEL 4 — Short Answers API → GET /v1/result ──
  Future<String> shortAnswer(String i, {String? units}) async {
    final r = await _client.get(_uri(Config.shortAnswers, {
      'i': i,
      if (units != null) 'units': units,
    }));
    _log('short', r);
    if (r.statusCode != 200) throw _err(r.statusCode);
    return r.body;
  }

  // ── PANEL 5 — Spoken Results API → GET /v1/spoken (returns a sentence) ──
  Future<String> spoken(String i, {String? units}) async {
    final r = await _client.get(_uri(Config.spokenResults, {
      'i': i,
      if (units != null) 'units': units,
    }));
    _log('spoken', r);
    if (r.statusCode != 200) throw _err(r.statusCode);
    return r.body;
  }

  // ── PANEL 2 — LLM API → GET /api/v1/llm-api (labeled plain text) ──
  Future<String> llm(String input, {int maxchars = 1500}) async {
    final r = await _client.get(_uri(Config.llmApi, {
      'input': input,
      'maxchars': '$maxchars',
    }));
    _log('llm', r);
    if (r.statusCode != 200) throw _err(r.statusCode);
    return r.body;
  }

  // ── PANEL 3 — Simple API → GET /v1/simple (image/gif). ──
  String simpleImageUrl(String i, {int width = 500}) =>
      _uri(Config.simpleApi, {'i': i, 'width': '$width'}).toString();

  /// Fetches the Simple API image bytes, validating the response so a 501
  /// (uninterpretable query) surfaces as a friendly error instead of a broken
  /// image. Returns the raw GIF bytes for Image.memory.
  Future<List<int>> simpleImage(String i, {int width = 600}) async {
    final r = await _client.get(Uri.parse(simpleImageUrl(i, width: width)));
    _log('simple', r);
    if (r.statusCode != 200) throw _err(r.statusCode);
    return r.bodyBytes;
  }

  // ── PANEL 6 — Fast Query Recognizer → GET /queryrecognizer/query.jsp ──
  //    JSON `query` is an ARRAY of string-valued fields.
  Future<RecognizerResult> recognize(String i, {String mode = 'Default'}) async {
    final r = await _client.get(_uri(Config.queryRecognizer, {
      'i': i,
      'mode': mode,
      'output': 'json',
    }));
    _log('recognizer', r);
    if (r.statusCode != 200) throw _err(r.statusCode);
    final root = jsonDecode(r.body) as Map<String, dynamic>;
    final q = (root['query'] is List && (root['query'] as List).isNotEmpty)
        ? (root['query'] as List).first as Map<String, dynamic>
        : <String, dynamic>{};
    final box = q['summarybox'];
    return RecognizerResult(
      accepted: q['accepted']?.toString() == 'true',
      domain: q['domain']?.toString() ?? '',
      score: q['resultsignificancescore']?.toString() ?? '',
      timing: q['timing']?.toString() ?? '',
      summaryPath: box is Map ? box['path']?.toString() : null,
    );
  }

  // ── PANEL 7 — Summary Boxes (two-step): recognizer → /summaryboxes/v1/query ──
  Future<SummaryResult> summary(String i) async {
    final rec = await recognize(i);
    final path = rec.summaryPath;
    if (path == null || path.isEmpty) {
      throw const WolframException(
          'لا يوجد صندوق ملخّص لهذا الطلب. جرّب كياناً معروفاً '
          '(دولة، عنصر كيميائي، مدينة).');
    }
    final r = await _client.get(_uri(Config.summaryBoxes, {'path': path}));
    _log('summary', r);
    if (r.statusCode != 200) throw _err(r.statusCode);
    // Rewrite root-relative URLs so images/links resolve off wolframalpha.com.
    final html = r.body.replaceAllMapped(
      RegExp(r'''(src|href)="/(?!/)'''),
      (m) => '${m[1]}="https://www.wolframalpha.com/',
    );
    return SummaryResult(html: html, path: path, domain: rec.domain);
  }

  // ── PANEL 1 & 8 — Full Results pods (output=json), with optional assumptions
  //    (the Instant Calculators pattern passes RAID-array assumption tokens). ──
  Future<List<Pod>> fullResultsPods(String input,
      {List<String> assumptions = const []}) async {
    final params = <String, dynamic>{
      'appid': _appId,
      'input': input,
      'output': 'json',
      'format': 'plaintext,image',
    };
    // queryParametersAll lets `assumption` repeat.
    final qp = <String, List<String>>{
      for (final e in params.entries) e.key: [e.value.toString()],
      if (assumptions.isNotEmpty) 'assumption': assumptions,
    };
    final uri = Uri.parse(Config.fullResults).replace(queryParameters: qp);
    final r = await _client.get(uri);
    _log('full', r);
    if (r.statusCode != 200) throw _err(r.statusCode);

    final qr = (jsonDecode(r.body) as Map<String, dynamic>)['queryresult']
            as Map<String, dynamic>? ??
        const {};
    if (qr['success'] != true) {
      final lang = qr['languagemsg'];
      if (lang is Map && lang['english'] != null) {
        throw WolframException('${lang['english']}'); // e.g. Arabic not supported
      }
      throw const WolframException('لم يُرجِع Wolfram نتيجة لهذا الطلب.');
    }

    final pods = <Pod>[];
    for (final p in (qr['pods'] as List?)?.whereType<Map>() ?? const <Map>[]) {
      final texts = <String>[];
      final imgs = <String>[];
      for (final sp in (p['subpods'] as List?)?.whereType<Map>() ?? const <Map>[]) {
        final t = (sp['plaintext'] ?? '').toString().trim();
        if (t.isNotEmpty) texts.add(t);
        final img = sp['img'];
        if (img is Map && (img['src'] ?? '').toString().isNotEmpty) {
          imgs.add(img['src'].toString());
        }
      }
      pods.add(Pod(title: (p['title'] ?? '').toString(), texts: texts, imageUrls: imgs));
    }
    return pods;
  }
}
