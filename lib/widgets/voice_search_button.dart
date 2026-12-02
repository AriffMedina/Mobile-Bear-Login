import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Mic button that turns speech into search text (on-device speech recognition;
/// on web it uses the browser's Web Speech API, available in Chrome).
class VoiceSearchButton extends StatefulWidget {
  const VoiceSearchButton({super.key, required this.onResult});

  /// Receives partial and final transcripts, so the list filters while speaking.
  final ValueChanged<String> onResult;

  @override
  State<VoiceSearchButton> createState() => _VoiceSearchButtonState();
}

class _VoiceSearchButtonState extends State<VoiceSearchButton> {
  final _speech = SpeechToText();
  bool _listening = false;

  void _stopped() {
    if (mounted) setState(() => _listening = false);
  }

  Future<void> _toggle() async {
    if (_listening) {
      await _speech.stop();
      _stopped();
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final available = await _speech.initialize(
      onStatus: (status) {
        if (status == SpeechToText.doneStatus || status == SpeechToText.notListeningStatus) _stopped();
      },
      onError: (error) {
        debugPrint('Speech error: ${error.errorMsg}');
        _stopped();
      },
    );
    if (!available) {
      messenger.showSnackBar(const SnackBar(content: Text('Voice search is not available on this device.')));
      return;
    }
    setState(() => _listening = true);
    await _speech.listen(
      onResult: (result) => widget.onResult(result.recognizedWords.trim()),
      listenOptions: SpeechListenOptions(partialResults: true, listenMode: ListenMode.search),
    );
  }

  @override
  void dispose() {
    _speech.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: _listening ? 'Stop listening' : 'Search by voice',
      onPressed: _toggle,
      color: _listening ? color.error : null,
      icon: Icon(_listening ? Icons.mic_rounded : Icons.mic_none_rounded),
    );
  }
}
