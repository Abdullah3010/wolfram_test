/// Final object the UI renders.
enum SolveStatus { solved, noContent, error }

class SolveResult {
  final SolveStatus status;
  final String questionText;      // echoed question
  final String answer;            // primary result / answer line
  final List<String> steps;       // step-by-step lines (may be empty)
  final List<String> imageUrls;   // any plot/diagram URLs Wolfram returned
  final String sourceUrl;         // Wolfram website link
  final String message;           // for noContent / error states
  final List<String> suggestions; // Wolfram 501 suggested inputs, if any

  SolveResult({
    required this.status,
    this.questionText = '',
    this.answer = '',
    this.steps = const [],
    this.imageUrls = const [],
    this.sourceUrl = '',
    this.message = '',
    this.suggestions = const [],
  });
}
