import 'package:flutter_test/flutter_test.dart';
import 'package:login_rive_animation/animation/snake_controller.dart';

void main() {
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
}
