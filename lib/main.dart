import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const WolframApisApp());
}

/// Demo app showcasing all eight Wolfram|Alpha API services.
/// Service documentation lives in docs/wolfram-api-research.md.
class WolframApisApp extends StatelessWidget {
  const WolframApisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wolfram|Alpha APIs',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      // Arabic-first UI → force RTL so labels lay out correctly. Per-result
      // widgets switch back to LTR where they show English/math output.
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const HomeScreen(),
    );
  }
}
