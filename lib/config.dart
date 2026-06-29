class Config {
  // --- Wolfram AppID ---
  // One AppID drives every service. It can be overridden at build time without
  // editing source:  fvm flutter run --dart-define=WOLFRAM_APP_ID=xxxx
  // (The committed default is a test key — production should proxy via a backend
  // so the key is never shipped inside the app.)
  static const String wolframAppId =
      String.fromEnvironment('WOLFRAM_APP_ID', defaultValue: 'W6RK46AX2H');

  // --- Documented base URLs, one per service (see docs/wolfram-api-research.md) ---
  static const String fullResults = 'https://api.wolframalpha.com/v2/query';
  static const String simpleApi = 'https://api.wolframalpha.com/v1/simple';
  static const String shortAnswers = 'https://api.wolframalpha.com/v1/result';
  static const String spokenResults = 'https://api.wolframalpha.com/v1/spoken';
  static const String llmApi = 'https://www.wolframalpha.com/api/v1/llm-api';
  static const String queryRecognizer =
      'https://www.wolframalpha.com/queryrecognizer/query.jsp';
  static const String summaryBoxes =
      'https://www.wolframalpha.com/summaryboxes/v1/query';

  // Back-compat alias used by the original WolframService (Full Results chat).
  static const String wolframBase = fullResults;
}
