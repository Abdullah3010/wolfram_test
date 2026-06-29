import 'package:flutter/material.dart';
import '../models/service_models.dart';

typedef ResultBuilder = Future<Widget> Function(String query);

/// Reusable detail-screen scaffold for the text-input services: a description,
/// an English query field, a Run button, and an async result area with loading
/// and friendly-error handling. Each service supplies how to render its result.
class ServiceScaffold extends StatefulWidget {
  final String title;
  final String description;
  final String hint;
  final String initialQuery;
  final ResultBuilder onRun;

  const ServiceScaffold({
    super.key,
    required this.title,
    required this.description,
    required this.onRun,
    this.hint = 'اكتب طلبك بالإنجليزية…',
    this.initialQuery = '',
  });

  @override
  State<ServiceScaffold> createState() => _ServiceScaffoldState();
}

class _ServiceScaffoldState extends State<ServiceScaffold> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialQuery);
  bool _loading = false;
  Widget? _result;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    final q = _controller.text.trim();
    if (q.isEmpty || _loading) return;
    setState(() {
      _loading = true;
      _error = null;
      _result = null;
    });
    try {
      final w = await widget.onRun(q);
      setState(() => _result = w);
    } on WolframException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = 'حدث خطأ غير متوقع.\n$e');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.description,
                style: TextStyle(color: Theme.of(context).colorScheme.outline)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  // Queries are English/math → lay the field out LTR.
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: TextField(
                      controller: _controller,
                      enabled: !_loading,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _run(),
                      decoration: InputDecoration(
                        hintText: widget.hint,
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _loading ? null : _run,
                  child: const Text('تشغيل'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: _loading
                    ? const Padding(
                        padding: EdgeInsets.only(top: 24),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : _error != null
                        ? ErrorBlock(message: _error!)
                        : _result ?? const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Friendly error panel (e.g. for 501 / unsupported-language responses).
class ErrorBlock extends StatelessWidget {
  final String message;
  const ErrorBlock({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.red.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
        ],
      ),
    );
  }
}

/// Renders a list of Wolfram pods (Full Results & Instant Calculators).
/// Forced LTR so English/math text and tables aren't bidi-reordered.
class PodsView extends StatelessWidget {
  final List<Pod> pods;
  const PodsView({super.key, required this.pods});

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final pod in pods)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (pod.title.isNotEmpty)
                    Text(pod.title,
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: accent)),
                  const SizedBox(height: 4),
                  for (final t in pod.texts)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: SelectableText(t),
                    ),
                  for (final url in pod.imageUrls)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Image.network(url,
                          errorBuilder: (_, __, ___) =>
                              const Text('(تعذّر تحميل الصورة)')),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
