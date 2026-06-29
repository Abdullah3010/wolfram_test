import 'package:flutter/material.dart';
import '../models/solve_result.dart';

/// Renders a [SolveResult] as the body of an assistant chat bubble.
/// Lives inside a scrollable chat list, so it returns a plain Column
/// (no inner scroll view, no Center).
class ResultView extends StatelessWidget {
  final SolveResult result;
  const ResultView({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    switch (result.status) {
      case SolveStatus.noContent:
        return _MessageBlock(
          icon: Icons.image_not_supported_outlined,
          title: 'لا يوجد محتوى تعليمي',
          body: result.message,
          color: Colors.orange,
        );
      case SolveStatus.error:
        return _MessageBlock(
          icon: Icons.error_outline,
          title: 'تعذّر الحل',
          body: result.message +
              (result.suggestions.isNotEmpty
                  ? '\n\nاقتراحات:\n- ${result.suggestions.take(5).join('\n- ')}'
                  : ''),
          color: Colors.red,
        );
      case SolveStatus.solved:
        // Wolfram answers/steps are English/math. Force LTR so expressions like
        // "0.375 ≈ 1/2.667" or "2 < x < 5" are not bidi-reordered by the app's
        // global RTL. Arabic labels still shape correctly inside an LTR block.
        return Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (result.questionText.isNotEmpty) ...[
              Text('كما فُهِم: ${result.questionText}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 8),
            ],
            const Text('الإجابة',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 4),
            SelectableText(result.answer.isEmpty ? '—' : result.answer),
            if (result.steps.isNotEmpty) ...[
              const Divider(height: 24),
              const Text('خطوات الحل',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              ...result.steps.asMap().entries.map(
                    (e) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text('${e.key + 1}. ${e.value}'),
                    ),
                  ),
            ],
            if (result.imageUrls.isNotEmpty) ...[
              const Divider(height: 24),
              const Text('رسوم',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              ...result.imageUrls.map(
                (u) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Image.network(u, errorBuilder: (_, __, ___) =>
                      const Text('(تعذّر تحميل الصورة)')),
                ),
              ),
            ],
            if (result.sourceUrl.isNotEmpty) ...[
              const Divider(height: 24),
              Text('المصدر: ${result.sourceUrl}',
                  style: const TextStyle(color: Colors.blue, fontSize: 12)),
            ],
          ],
          ),
        );
    }
  }
}

class _MessageBlock extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final Color color;
  const _MessageBlock({
    required this.icon,
    required this.title,
    required this.body,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(width: 8),
            Text(title,
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
        const SizedBox(height: 8),
        Text(body),
      ],
    );
  }
}
