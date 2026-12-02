import 'package:flutter/material.dart';
import 'package:login_rive_animation/services/herpetario_api.dart';
import 'package:login_rive_animation/theme/app_theme.dart';
import 'package:login_rive_animation/widgets/markdown_text.dart';
import 'package:login_rive_animation/widgets/screen_banner.dart';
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
    (Icons.restaurant_rounded, 'Who needs to be fed today?'),
    (Icons.thermostat_rounded, 'What temperature does a leopard gecko need?'),
    (Icons.monitor_weight_outlined, 'Which of my reptiles is the heaviest?'),
  ];
  static const _maxWidth = 720.0;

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
      appBar: AppBar(title: const Text('Assistant')),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxWidth),
                child: ListView(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  children: [
                    const ScreenBanner(
                      title: 'Ask the keeper',
                      subtitle: 'Answers come from your own collection.',
                    ),
                    const SizedBox(height: 18),
                    if (_messages.isEmpty)
                      for (final (icon, text) in _suggestions) _Suggestion(icon: icon, text: text, onTap: () => _send(text)),
                    for (final m in _messages) _Bubble(text: m['text']!, mine: m['role'] == 'user'),
                    if (_waiting)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Lottie.asset(ReptileAnimations.loading, width: 64, height: 64),
                      ),
                  ],
                ),
              ),
            ),
          ),
          DecoratedBox(
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.line)),
            ),
            child: SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _maxWidth),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _input,
                            enabled: !_waiting,
                            textInputAction: TextInputAction.send,
                            onSubmitted: _send,
                            decoration: const InputDecoration(
                              hintText: 'Ask about your reptiles',
                              fillColor: AppColors.paper,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        IconButton.filled(
                          tooltip: 'Send',
                          style: IconButton.styleFrom(
                            minimumSize: const Size(52, 52),
                            shape: RoundedRectangleBorder(borderRadius: AppRadius.control),
                          ),
                          onPressed: _waiting ? null : () => _send(_input.text),
                          icon: const Icon(Icons.arrow_upward_rounded),
                        ),
                      ],
                    ),
                  ),
                ),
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

class _Suggestion extends StatelessWidget {
  const _Suggestion({required this.icon, required this.text, required this.onTap});

  final IconData icon;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: onTap,
          leading: CircleAvatar(
            backgroundColor: AppColors.sage,
            foregroundColor: AppColors.moss,
            child: Icon(icon, size: 20),
          ),
          title: Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
          trailing: const Icon(Icons.arrow_forward_rounded, color: AppColors.muted),
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text, required this.mine});

  final String text;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    const corner = Radius.circular(14);
    const tail = Radius.circular(4);
    final bubble = Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      constraints: const BoxConstraints(maxWidth: 480),
      decoration: BoxDecoration(
        color: mine ? AppColors.moss : Colors.white,
        border: mine ? null : Border.all(color: AppColors.line),
        borderRadius: BorderRadius.only(
          topLeft: mine ? corner : tail,
          topRight: corner,
          bottomLeft: corner,
          bottomRight: mine ? tail : corner,
        ),
      ),
      child: mine
          ? Text(text, style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.4))
          : MarkdownText(text, style: const TextStyle(color: AppColors.ink, fontSize: 15, height: 1.45)),
    );
    if (mine) return Align(alignment: Alignment.centerRight, child: bubble);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(right: 10, top: 2),
          child: CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.sage,
            foregroundColor: AppColors.moss,
            child: Icon(Icons.spa_rounded, size: 18),
          ),
        ),
        Flexible(child: bubble),
      ],
    );
  }
}
