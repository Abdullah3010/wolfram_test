import 'package:flutter/material.dart';
import '../models/solve_result.dart';
import '../services/wolfram_service.dart';
import '../services/solve_pipeline.dart';
import 'result_widgets.dart';

/// PANEL 1 — Full Results API (chat-style "Solve").
/// Type a question → Full Results API (output=json) → answer + steps + images.
/// (This is the original Scan & Solve experience, now one of eight panels.)
class _Message {
  final bool isUser;
  final String text;
  final SolveResult? result;
  _Message.user(this.text)
      : isUser = true,
        result = null;
  _Message.assistant(this.result)
      : isUser = false,
        text = '';
}

class FullResultsScreen extends StatefulWidget {
  const FullResultsScreen({super.key});
  @override
  State<FullResultsScreen> createState() => _FullResultsScreenState();
}

class _FullResultsScreenState extends State<FullResultsScreen> {
  final _pipeline = SolvePipeline(wolfram: WolframService());
  final _controller = TextEditingController();
  final _scroll = ScrollController();

  final List<_Message> _messages = [];
  bool _loading = false;

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _loading) return;

    setState(() {
      _messages.add(_Message.user(text));
      _loading = true;
      _controller.clear();
    });
    _scrollToBottom();

    final res = await _pipeline.run(text);

    setState(() {
      _messages.add(_Message.assistant(res));
      _loading = false;
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('النتائج الكاملة — Full Results')),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty && !_loading
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('اكتب مسألة رياضية أو علمية بالإنجليزية ثم أرسل',
                          textAlign: TextAlign.center),
                    ),
                  )
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.all(12),
                    itemCount: _messages.length + (_loading ? 1 : 0),
                    itemBuilder: (context, i) {
                      if (i >= _messages.length) return const _TypingBubble();
                      final m = _messages[i];
                      return m.isUser
                          ? _UserBubble(text: m.text)
                          : _AssistantBubble(result: m.result!);
                    },
                  ),
          ),
          const Divider(height: 1),
          _InputBar(
            controller: _controller,
            enabled: !_loading,
            onSend: _send,
          ),
        ],
      ),
    );
  }
}

class _UserBubble extends StatelessWidget {
  final String text;
  const _UserBubble({required this.text});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints:
            BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(text),
      ),
    );
  }
}

class _AssistantBubble extends StatelessWidget {
  final SolveResult result;
  const _AssistantBubble({required this.result});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        constraints:
            BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.86),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14),
        ),
        child: ResultView(result: result),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return const Align(
      alignment: AlignmentDirectional.centerStart,
      child: Padding(
        padding: EdgeInsets.only(bottom: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2)),
            SizedBox(width: 10),
            Text('يحل المسألة…'),
          ],
        ),
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  final TextEditingController controller;
  final bool enabled;
  final VoidCallback onSend;
  const _InputBar({
    required this.controller,
    required this.enabled,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                enabled: enabled,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                decoration: const InputDecoration(
                  hintText: 'اكتب سؤالك…',
                  border: OutlineInputBorder(),
                  isDense: true,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: enabled ? onSend : null,
              icon: const Icon(Icons.send),
            ),
          ],
        ),
      ),
    );
  }
}
