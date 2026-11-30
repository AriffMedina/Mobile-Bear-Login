import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:login_rive_animation/animation/snake_controller.dart';
import 'package:login_rive_animation/screens/login_screen.dart';
import 'package:login_rive_animation/widgets/snake_character.dart';

void main() {
  testWidgets('real edits, focus and visibility drive the login character', (
    tester,
  ) async {
    // Keep the character loading while exercising the real login controls.
    final pendingAsset = Completer<ByteData?>();
    final messenger = tester.binding.defaultBinaryMessenger;
    late MockStreamHandlerEventSink network;
    messenger.setMockStreamHandler(
      const EventChannel('dev.fluttercommunity.plus/connectivity_status'),
      MockStreamHandler.inline(onListen: (_, sink) {
        network = sink;
      }),
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/connectivity'),
      (_) async => ['wifi'],
    );
    tester.binding.defaultBinaryMessenger.setMockMessageHandler(
      'flutter/assets',
      (_) => pendingAsset.future,
    );
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    final snake = tester
        .widget<SnakeCharacter>(find.byType(SnakeCharacter))
        .controller;
    final email = find.widgetWithText(TextField, 'Email');
    final password = find.widgetWithText(TextField, 'Password');

    network.success(['none']);
    await tester.pump();
    expect(snake.isConnected, isFalse);
    network.success(['wifi']);
    await tester.pump();
    expect(snake.isConnected, isTrue);

    await tester.enterText(email, 'alex');
    expect(snake.mood, SnakeMood.confused);
    await tester.enterText(email, 'alex@example.org');
    expect(snake.mood, SnakeMood.surprised);
    await tester.enterText(email, '');
    expect(snake.mood, SnakeMood.idle);
    await tester.enterText(password, 'x');
    expect(snake.mood, SnakeMood.hideEyes);
    await tester.tap(find.byIcon(Icons.visibility));
    await tester.pump();
    expect(snake.isPasswordVisible, isTrue);

    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pump();
    expect(snake.hasError, isTrue);
    expect(find.text('Ingresa tu correo y contraseña.'), findsOneWidget);
    await tester.tap(email);
    await tester.pump();
    expect(snake.hasError, isTrue);
    expect(snake.isPasswordVisible, isFalse);
    await tester.enterText(email, 'alex');
    expect(snake.hasError, isFalse);
    expect(snake.mood, SnakeMood.confused);
  });
}
