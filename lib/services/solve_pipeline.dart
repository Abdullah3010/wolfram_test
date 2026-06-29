import '../models/solve_result.dart';
import 'wolfram_service.dart';

/// Orchestrates: chat text query -> Wolfram (JSON) -> SolveResult.
/// (No vision/LLM step — the user types the question directly.)
class SolvePipeline {
  final WolframService wolfram;
  SolvePipeline({required this.wolfram});

  Future<SolveResult> run(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return SolveResult(
        status: SolveStatus.error,
        message: 'اكتب سؤالاً أولاً.',
      );
    }

    final WolframResult res;
    try {
      res = await wolfram.query(trimmed);
    } catch (e) {
      return SolveResult(
        status: SolveStatus.error,
        questionText: trimmed,
        message: 'تعذّر الاتصال بمحرك الحل.\n($e)',
      );
    }

    if (!res.ok) {
      return SolveResult(
        status: SolveStatus.error,
        questionText: trimmed,
        message: 'تعذّر حل هذه المسألة بالصيغة الحالية.',
        suggestions: res.suggestions,
      );
    }

    return SolveResult(
      status: SolveStatus.solved,
      questionText: res.query.isNotEmpty ? res.query : trimmed,
      answer: res.answer,
      steps: res.steps,
      imageUrls: res.imageUrls,
      sourceUrl: res.sourceUrl,
    );
  }
}
