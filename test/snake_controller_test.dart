import 'package:flutter_test/flutter_test.dart';
import 'package:login_rive_animation/animation/snake_controller.dart';

void main() {
  test('network loss and restoration update the character without a login', () {
    final snake = SnakeController()..networkChanged(false);
    expect(snake.isConnected, isFalse);
    snake.beginLogin();
    expect(snake.isConnected, isFalse);
    snake.fail(disconnected: true);
    snake.networkChanged(true);
    expect(snake.isConnected, isTrue);
    expect(snake.hasError, isFalse);
  });

  test('password focus hides eyes, visibility peeks, blur returns to idle', () {
    final snake = SnakeController();
    expect(snake.mood, SnakeMood.idle);
    snake.passwordChanged(focused: true, visible: false);
    expect(snake.mood, SnakeMood.hideEyes);
    expect(snake.isPasswordVisible, isFalse);
    snake.passwordChanged(focused: true, visible: true);
    expect(snake.mood, SnakeMood.idle);
    expect(snake.isPasswordVisible, isTrue);
    snake.passwordChanged(focused: false, visible: true);
    expect(snake.isPasswordVisible, isFalse);
    expect(snake.mood, SnakeMood.idle);
  });

  test('network failure stays offline until retry; retry can succeed', () {
    final snake = SnakeController()..beginLogin();
    expect(snake.isLoading, isTrue);
    snake.fail(disconnected: true);
    expect(snake.isLoading, isFalse);
    expect(snake.isConnected, isFalse);
    expect(snake.hasError, isFalse);
    snake.clearError();
    expect(snake.isConnected, isFalse);
    snake.beginLogin();
    expect(snake.isConnected, isTrue);
    expect(snake.isLoading, isTrue);
    snake.succeed();
    expect(snake.isLoading, isFalse);
    expect(snake.isSuccess, isTrue);
    expect(snake.hasError, isFalse);
  });

  test('an editing notification only clears a credential error', () {
    final snake = SnakeController()..beginLogin();
    void edit() {
      snake.clearError();
      snake.fieldsChanged(
        focusedEmail: 'a@b.org',
        passwordFocused: false,
        passwordVisible: false,
      );
    }

    edit();
    expect(snake.isLoading, isTrue);
    snake.fail(disconnected: true);
    edit();
    expect(snake.isConnected, isFalse);
    snake.beginLogin();
    snake.succeed();
    edit();
    expect(snake.isSuccess, isTrue);
  });

  test('credential failure clears loading and can be cleared on editing', () {
    final snake = SnakeController()..beginLogin();
    snake.fail();
    expect(snake.hasError, isTrue);
    expect(snake.isConnected, isTrue);
    expect(snake.isLoading, isFalse);
    snake.clearError();
    expect(snake.hasError, isFalse);
    snake.succeed();
    snake.beginLogin();
    expect(snake.isSuccess, isFalse);
  });
  test('cancelling a login stops loading without an error', () {
    final snake = SnakeController()..beginLogin();
    snake.cancelLogin();
    expect(snake.isLoading, isFalse);
    expect(snake.hasError, isFalse);
    expect(snake.isSuccess, isFalse);
  });
}
