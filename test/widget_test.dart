// Smoke test for the Wolfram|Alpha APIs home screen (8 service tiles).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:wolfram_test/main.dart';
import 'package:wolfram_test/screens/home_screen.dart';

void main() {
  test('There are eight services defined', () {
    expect(kServices.length, 8);
  });

  testWidgets('Home renders the service grid', (WidgetTester tester) async {
    await tester.pumpWidget(const WolframApisApp());

    // App bar title and a scrollable grid of tiles.
    expect(find.text('واجهات Wolfram|Alpha'), findsOneWidget);
    expect(find.byType(GridView), findsOneWidget);

    // The first tile is visible (others may be lazily built off-screen).
    expect(find.text('Full Results'), findsOneWidget);
    expect(find.text('النتائج الكاملة'), findsOneWidget);
  });
}
