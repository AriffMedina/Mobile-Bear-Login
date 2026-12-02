import 'package:rive/rive.dart';

enum SnakeMood { idle, hideEyes, confused, sad, surprised, sleep }

/// Holds login state even when the Rive asset has not finished loading.
class SnakeController {
  // Used only for the character's expression while typing.
  static final _completeEmail = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  StateMachineController? _machine;
  Artboard? _artboard;
  String? _pendingTrigger;
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  bool _hasError = false;
  bool _isSuccess = false;
  bool _isConnected = true;
  bool _hasNetwork = true;
  SnakeMood _mood = SnakeMood.idle;

  bool get isPasswordVisible => _isPasswordVisible;
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;
  bool get isSuccess => _isSuccess;
  bool get isConnected => _isConnected;
  SnakeMood get mood => _mood;

  void attach(Artboard artboard) {
    detach();
    final machine = StateMachineController.fromArtboard(
      artboard,
      'SnakeController',
    );
    if (machine == null) {
      throw const FormatException('Missing SnakeController state machine');
    }
    for (final name in _booleans.keys) {
      if (machine.getBoolInput(name) == null) {
        machine.dispose();
        throw FormatException('Missing boolean input: $name');
      }
    }
    if (machine.getNumberInput('mood') == null ||
        machine.getTriggerInput('triggerSuccess') == null ||
        machine.getTriggerInput('triggerError') == null) {
      machine.dispose();
      throw const FormatException('Missing SnakeController mood or triggers');
    }
    _machine = machine;
    _artboard = artboard;
    artboard.addController(machine);
    _sync();
  }

  Map<String, bool> get _booleans => {
    'isPasswordVisible': isPasswordVisible,
    'isLoading': isLoading,
    'hasError': hasError,
    'isSuccess': isSuccess,
    'isConnected': isConnected,
  };

  void passwordChanged({required bool focused, required bool visible}) =>
      fieldsChanged(
        focusedEmail: '',
        passwordFocused: focused,
        passwordVisible: visible,
      );

  void fieldsChanged({
    required String focusedEmail,
    required bool passwordFocused,
    required bool passwordVisible,
  }) {
    _isPasswordVisible = passwordFocused && passwordVisible;
    final email = focusedEmail.trim();
    if (passwordFocused) {
      _mood = passwordVisible ? SnakeMood.idle : SnakeMood.hideEyes;
    } else if (email.isEmpty) {
      _mood = SnakeMood.idle;
    } else {
      _mood = _completeEmail.hasMatch(email)
          ? SnakeMood.surprised
          : SnakeMood.confused;
    }
    _sync();
  }

  void clearError() {
    if (!_hasError) return;
    _hasError = false;
    _pendingTrigger = null;
    _sync();
  }

  void networkChanged(bool available) {
    _hasNetwork = available;
    _isConnected = available;
    _sync();
  }

  void beginLogin() {
    _isLoading = true;
    _hasError = false;
    _isSuccess = false;
    // A retry is the next opportunity to learn whether Firebase is reachable.
    _isConnected = _hasNetwork;
    _pendingTrigger = null;
    _sync();
  }

  void succeed() {
    if (isSuccess) return;
    _isLoading = false;
    _isSuccess = true;
    _hasError = false;
    _isConnected = true;
    _pendingTrigger = 'triggerSuccess';
    _sync();
  }

  /// The user backed out (e.g. closed the Google window): stop loading
  /// without the angry reaction, since nothing went wrong.
  void cancelLogin() {
    _isLoading = false;
    _pendingTrigger = null;
    _sync();
  }

  void fail({bool disconnected = false}) {
    _isLoading = false;
    _isSuccess = false;
    _isConnected = _hasNetwork && !disconnected;
    _hasError = !disconnected;
    _pendingTrigger = disconnected ? null : 'triggerError';
    _sync();
  }

  void setMood(SnakeMood value) {
    _mood = value;
    _sync();
  }

  void _sync() {
    final machine = _machine;
    if (machine == null) return;
    for (final entry in _booleans.entries) {
      // Rive.change compares the previous value, avoiding repeated transitions.
      machine.getBoolInput(entry.key)!.change(entry.value);
    }
    machine.getNumberInput('mood')!.change(mood.index.toDouble());
    // An edit or retry may supersede a one-shot before Rive advances a frame.
    if (!hasError) machine.getTriggerInput('triggerError')!.change(false);
    if (!isSuccess) machine.getTriggerInput('triggerSuccess')!.change(false);
    final trigger = _pendingTrigger;
    if (trigger != null) {
      machine.getTriggerInput(trigger)!.fire();
      _pendingTrigger = null;
    }
  }

  void detach() {
    final machine = _machine;
    if (machine == null) return;
    _artboard?.removeController(machine);
    _machine = null;
    _artboard = null;
  }
}
