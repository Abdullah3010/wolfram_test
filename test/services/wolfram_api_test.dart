// Per-panel data-layer tests. Each service is driven with a MockClient returning
// a representative real response, asserting the parsing + error handling.

import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wolfram_test/models/service_models.dart';
import 'package:wolfram_test/services/wolfram_api.dart';

/// WolframApi whose every request returns [body] with [status].
WolframApi apiText(String body, {int status = 200}) =>
    WolframApi(client: MockClient((_) async => http.Response(body, status)));

/// WolframApi whose every request returns raw [bytes].
WolframApi apiBytes(List<int> bytes, {int status = 200}) => WolframApi(
    client: MockClient((_) async => http.Response.bytes(bytes, status,
        headers: {'content-type': 'image/gif'})));

void main() {
  group('Panel 2 — LLM API', () {
    test('returns labeled text', () async {
      final text = await apiText('Query:\n"2+2"\n\nResult:\n4').llm('2+2');
      expect(text, contains('Result'));
      expect(text, contains('4'));
    });
    test('501 → WolframException', () {
      expect(() => apiText('no', status: 501).llm('???'),
          throwsA(isA<WolframException>()));
    });
  });

  group('Panel 3 — Simple API', () {
    test('returns image bytes', () async {
      final bytes = await apiBytes([0x47, 0x49, 0x46, 0x38]).simpleImage('2+2');
      expect(bytes, isNotEmpty);
    });
    test('501 → WolframException', () {
      expect(() => apiBytes(const [], status: 501).simpleImage('???'),
          throwsA(isA<WolframException>()));
    });
  });

  group('Panel 4 — Short Answers API', () {
    test('returns one short line', () async {
      expect(await apiText('405737 km (kilometers)').shortAnswer('distance'),
          '405737 km (kilometers)');
    });
    test('501 → WolframException', () {
      expect(() => apiText('no', status: 501).shortAnswer('???'),
          throwsA(isA<WolframException>()));
    });
  });

  group('Panel 5 — Spoken Results API', () {
    test('returns a spoken sentence', () async {
      final t = await apiText('The distance is about 3966 kilometers').spoken('x');
      expect(t, contains('3966 kilometers'));
    });
    test('501 → WolframException', () {
      expect(() => apiText('no', status: 501).spoken('???'),
          throwsA(isA<WolframException>()));
    });
  });

  group('Panel 6 — Fast Query Recognizer API', () {
    test('parses accepted result (query is an ARRAY)', () async {
      final api = apiText(jsonEncode({
        'version': '0.2',
        'query': [
          {
            'i': 'France',
            'accepted': 'true',
            'timing': '1.5',
            'domain': 'countries',
            'resultsignificancescore': '70',
            'summarybox': {'path': 'countries/e/br/du/gh'},
          }
        ],
      }));
      final r = await api.recognize('France');
      expect(r.accepted, isTrue);
      expect(r.domain, 'countries');
      expect(r.score, '70');
      expect(r.summaryPath, 'countries/e/br/du/gh');
    });
    test('parses a not-accepted result', () async {
      final api = apiText(jsonEncode({
        'query': [
          {'i': 'asdf', 'accepted': 'false', 'resultsignificancescore': '0'}
        ]
      }));
      final r = await api.recognize('asdf');
      expect(r.accepted, isFalse);
      expect(r.summaryPath, isNull);
    });
  });

  group('Panel 7 — Summary Boxes API (two-step)', () {
    test('chains recognizer → summary-box HTML', () async {
      final api = WolframApi(client: MockClient((req) async {
        if (req.url.path.contains('queryrecognizer')) {
          return http.Response(
              jsonEncode({
                'query': [
                  {'i': 'France', 'accepted': 'true', 'domain': 'countries',
                   'summarybox': {'path': 'countries/x'}}
                ]
              }),
              200);
        }
        return http.Response(
            "<div class='wasb'><div class='wasb-title'>France</div></div>", 200);
      }));
      final s = await api.summary('France');
      expect(s.path, 'countries/x');
      expect(s.html, contains('wasb-title'));
    });

    test('no summary path → WolframException', () {
      final api = apiText(jsonEncode({
        'query': [
          {'i': 'x', 'accepted': 'false'}
        ]
      }));
      expect(() => api.summary('x'), throwsA(isA<WolframException>()));
    });

    test('rewrites root-relative asset URLs to absolute', () async {
      final api = WolframApi(client: MockClient((req) async {
        if (req.url.path.contains('queryrecognizer')) {
          return http.Response(
              jsonEncode({'query': [{'summarybox': {'path': 'p'}}]}), 200);
        }
        return http.Response('<img src="/files/a.png"/>', 200);
      }));
      final s = await api.summary('France');
      expect(s.html, contains('https://www.wolframalpha.com/files/a.png'));
    });
  });

  group('Panel 1 & 8 — Full Results pods', () {
    test('parses pods with text and image', () async {
      final api = apiText(jsonEncode({
        'queryresult': {
          'success': true,
          'pods': [
            {'title': 'Input interpretation',
             'subpods': [{'plaintext': 'France | population'}]},
            {'title': 'Result',
             'subpods': [{'plaintext': '66.4 million people',
                          'img': {'src': 'https://x/y.png'}}]},
          ]
        }
      }));
      final pods = await api.fullResultsPods('population of France');
      expect(pods.length, 2);
      expect(pods.first.title, 'Input interpretation');
      expect(pods[1].texts.first, '66.4 million people');
      expect(pods[1].imageUrls.single, 'https://x/y.png');
    });

    test('Panel 8 calculator: forwards RAID-array assumptions', () async {
      Uri? captured;
      final api = WolframApi(client: MockClient((req) async {
        captured = req.url;
        return http.Response(
            jsonEncode({
              'queryresult': {
                'success': true,
                'pods': [
                  {'title': 'Results',
                   'subpods': [{'plaintext': 'total RAID capacity | 1 TB'}]}
                ]
              }
            }),
            200);
      }));
      final pods = await api.fullResultsPods('RAID array', assumptions: const [
        'FSelect_**RAIDArray-',
        '*FP.RAIDArray.RAIDLevel-_RAID6',
        '*F.RAIDArray.disks-_4',
      ]);
      expect(pods.single.texts.first, contains('1 TB'));
      expect(captured!.queryParametersAll['assumption'],
          containsAll(['FSelect_**RAIDArray-', '*F.RAIDArray.disks-_4']));
    });

    test('unsupported language (Arabic) → WolframException with engine message',
        () {
      final api = apiText(jsonEncode({
        'queryresult': {
          'success': false,
          'languagemsg': {
            'english': 'Wolfram|Alpha does not yet support Arabic or Persian.'
          }
        }
      }));
      expect(
        () => api.fullResultsPods('عاصمة فرنسا'),
        throwsA(isA<WolframException>()
            .having((e) => e.message, 'message', contains('Arabic'))),
      );
    });
  });
}
