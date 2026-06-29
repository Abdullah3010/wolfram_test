// Panel 1 — Full Results "solve" client tests (the chat pipeline's data layer).

import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wolfram_test/services/wolfram_service.dart';

WolframService svc(String body, {int status = 200}) =>
    WolframService(client: MockClient((_) async => http.Response(body, status)));

void main() {
  group('Panel 1 — Full Results (solve)', () {
    test('parses input interpretation + primary answer', () async {
      final r = await svc(jsonEncode({
        'queryresult': {
          'success': true,
          'pods': [
            {'id': 'Input', 'subpods': [{'plaintext': '2 + 2'}]},
            {'id': 'Result', 'primary': true, 'subpods': [{'plaintext': '4'}]},
          ]
        }
      })).query('2+2');
      expect(r.ok, isTrue);
      expect(r.query, '2 + 2');
      expect(r.answer, '4');
    });

    test('collects a plot image from a visual pod', () async {
      final r = await svc(jsonEncode({
        'queryresult': {
          'success': true,
          'pods': [
            {'id': 'Result', 'primary': true, 'subpods': [{'plaintext': 'sin(x)'}]},
            {'id': 'Plot', 'subpods': [
              {'plaintext': '', 'img': {'src': 'https://x/plot.png', 'type': 'Plot'}}
            ]},
          ]
        }
      })).query('plot sin(x)');
      expect(r.imageUrls, contains('https://x/plot.png'));
    });

    test('success:false → ok:false with suggestions', () async {
      final r = await svc(jsonEncode({
        'queryresult': {
          'success': false,
          'didyoumeans': {'val': 'pythagorean theorem'}
        }
      })).query('pythagoras therom');
      expect(r.ok, isFalse);
      expect(r.suggestions, contains('pythagorean theorem'));
    });

    test('non-200 throws', () {
      expect(() => svc('bad', status: 403).query('x'), throwsA(isA<Exception>()));
    });
  });
}
