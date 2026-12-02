import 'package:flutter/material.dart';
import 'package:login_rive_animation/services/herpetario_api.dart';
import 'package:login_rive_animation/theme/app_theme.dart';
import 'package:login_rive_animation/widgets/status_view.dart';
import 'package:lottie/lottie.dart';

/// Chat with an AI assistant that knows the keeper's collection.
class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  static const _suggestions = [
    'Who needs to be fed today?',
    'What temperature does a leopard gecko need?',
    'Which of my reptiles is the heaviest?',
  ];

  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _messages = <Map<String, String>>[];
  bool _waiting = false;

  Future<void> _send(String text) async {
    final question = text.trim();
    if (question.isEmpty || _waiting) return;
    _input.clear();
    setState(() {
      _messages.add({'role': 'user', 'text': question});
      _waiting = true;
    });
    _scrollToEnd();
    try {
      final reply = await HerpetarioApi.askAssistant(List.of(_messages));
      if (!mounted) return;
      setState(() => _messages.add({'role': 'model', 'text': reply}));
    } catch (e) {
      debugPrint('Assistant failed: $e');
      if (!mounted) return;
      // Drop the unanswered question so the next request isn't built on it.
      setState(() => _messages.removeLast());
      _input.text = question;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('The assistant is not available right now. Try again.')),
      );
    } finally {
      if (mounted) setState(() => _waiting = false);
      _scrollToEnd();
    }
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Herpetarium assistant')),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? _Intro(onPick: _send)
                : ListView(
                    controller: _scroll,
                    padding: const EdgeInsets.all(16),
                    children: [
                      for (final m in _messages) _Bubble(text: m['text']!, mine: m['role'] == 'user'),
                      if (_waiting)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Lottie.asset(ReptileAnimations.loading, width: 70, height: 70),
                        ),
                    ],
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      enabled: !_waiting,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _send,
                      decoration: const InputDecoration(hintText: 'Ask about your reptiles…'),
                    ),
                  ),
                  IconButton.filled(
                    tooltip: 'Send',
                    onPressed: _waiting ? null : () => _send(_input.text),
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }
}

class _Intro extends StatelessWidget {
  const _Intro({required this.onPick});

  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Lottie.asset(ReptileAnimations.hero, height: 120),
        const SizedBox(height: 8),
        Text('Ask me about your collection',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        const Text('Feeding, temperatures, humidity and diets.',
            textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted)),
        const SizedBox(height: 20),
        for (final s in _AssistantScreenState._suggestions)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ActionChip(label: Text(s), onPressed: () => onPick(s)),
          ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text, required this.mine});

  final String text;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: const BoxConstraints(maxWidth: 320),
        decoration: BoxDecoration(
          color: mine ? AppColors.moss : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: mine ? null : Border.all(color: const Color(0xFFE2E3D9)),
        ),
        child: SelectableText(text, style: TextStyle(color: mine ? Colors.white : AppColors.ink)),
      ),
    );
  }
}
