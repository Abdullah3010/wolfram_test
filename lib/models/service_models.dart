import 'package:flutter/material.dart';

/// Metadata for a service tile on the home screen.
class ServiceInfo {
  final String id;
  final String nameAr; // Arabic label
  final String nameEn; // English sub-label
  final String descAr; // one-line description
  final IconData icon;
  final Color color;

  const ServiceInfo({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.descAr,
    required this.icon,
    required this.color,
  });
}

/// A single Wolfram result "pod" (used by Full Results & Instant Calculators).
class Pod {
  final String title;
  final List<String> texts;
  final List<String> imageUrls;
  const Pod({required this.title, this.texts = const [], this.imageUrls = const []});
}

/// Parsed Fast Query Recognizer response.
class RecognizerResult {
  final bool accepted;
  final String domain;
  final String score;
  final String timing;
  final String? summaryPath;
  const RecognizerResult({
    required this.accepted,
    this.domain = '',
    this.score = '',
    this.timing = '',
    this.summaryPath,
  });
}

/// Parsed Summary Boxes response (chained recognizer → summary box).
class SummaryResult {
  final String html; // XHTML fragment (<div class="wasb">…)
  final String path;
  final String domain;
  const SummaryResult({required this.html, this.path = '', this.domain = ''});
}

/// Raised when Wolfram can't interpret the input (HTTP 501) or another error
/// occurs. Carries an Arabic, user-facing message.
class WolframException implements Exception {
  final String message;
  const WolframException(this.message);
  @override
  String toString() => message;
}
