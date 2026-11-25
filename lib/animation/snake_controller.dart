import 'package:rive/rive.dart';

enum SnakeMood { idle, hideEyes, confused, sad, surprised, sleep }

/// Holds login state even when the Rive asset has not finished loading.
class SnakeController {
  StateMachineController? _machine;
  Artboard? _artboard;
  String? _pendingTrigger;
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  bool _hasError = false;
  bool _isSuccess = false;
  bool _isConnected = true;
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

  void passwordChanged({required bool focused, required bool visible}) {
    _isPasswordVisible = focused && visible;
    _mood = focused && !visible ? SnakeMood.hideEyes : SnakeMood.idle;
    _sync();
  }

  void clearError() {
    _hasError = false;
    _sync();
  }

  void beginLogin() {
    _isLoading = true;
    _hasError = false;
    _isSuccess = false;
    // A retry is the next opportunity to learn whether Firebase is reachable.
    _isConnected = true;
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

  void fail({bool disconnected = false}) {
    _isLoading = false;
    _isSuccess = false;
    _isConnected = !disconnected;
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
    machine.dispose();
    _machine = null;
    _artboard = null;
  }
}
