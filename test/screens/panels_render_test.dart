// Render tests: each panel's screen builds and shows its controls (no network —
// nothing is fetched until the user presses run/compute).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wolfram_test/screens/full_results_screen.dart';
import 'package:wolfram_test/screens/service_screens.dart';

Widget _wrap(Widget child) => MaterialApp(
      home: Directionality(textDirection: TextDirection.rtl, child: child),
    );

void main() {
  testWidgets('Panel 1 — Full Results screen renders chat input', (t) async {
    await t.pumpWidget(_wrap(const FullResultsScreen()));
    expect(find.textContaining('Full Results'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byIcon(Icons.send), findsOneWidget);
  });

  // Panels 2–7 share the ServiceScaffold (query field + "تشغيل" run button).
  final scaffoldPanels = <String, Widget>{
    'Panel 2 — LLM': const LlmScreen(),
    'Panel 3 — Simple': const SimpleScreen(),
    'Panel 4 — Short Answers': const ShortAnswersScreen(),
    'Panel 5 — Spoken': const SpokenScreen(),
    'Panel 6 — Query Recognizer': const RecognizerScreen(),
    'Panel 7 — Summary Boxes': const SummaryScreen(),
  };
  scaffoldPanels.forEach((name, screen) {
    testWidgets('$name screen renders input + run', (t) async {
      await t.pumpWidget(_wrap(screen));
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('تشغيل'), findsOneWidget);
    });
  });

  testWidgets('Panel 8 — Instant Calculators renders the form', (t) async {
    await t.pumpWidget(_wrap(const CalculatorScreen()));
    expect(find.text('احسب'), findsOneWidget);
    expect(find.byType(DropdownButton<String>), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget); // disks field
  });
}
