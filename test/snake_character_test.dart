@TestOn('browser')
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:login_rive_animation/animation/snake_controller.dart';
import 'package:login_rive_animation/widgets/snake_character.dart';
import 'package:rive/rive.dart';

class _SnakeBundle extends CachingAssetBundle {
  _SnakeBundle(this.bytes);
  final ByteData bytes;

  @override
  Future<ByteData> load(String key) {
    expect(key, 'assets/snake.riv');
    return SynchronousFuture(bytes);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _SnakeBundle bundle;
  setUpAll(() async {
    await RiveFile.initialize();
    final response = await http.get(Uri.base.resolve('/assets/snake.riv'));
    expect(response.statusCode, 200);
    bundle = _SnakeBundle(ByteData.sublistView(response.bodyBytes));
  });

  Future<void> showSnake(
    WidgetTester tester,
    SnakeController controller, {
    bool reducedMotion = false,
    FocusNode? fieldFocus,
    double? width,
  }) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(builder: (context) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: reducedMotion),
            child: SingleChildScrollView(
              child: Column(children: [
                DefaultAssetBundle(
                  bundle: bundle,
                  child: SizedBox(width: width, child: SnakeCharacter(controller: controller)),
                ),
                if (fieldFocus != null) TextField(focusNode: fieldFocus, obscureText: true),
              ]),
            ),
          );
        }),
      ),
    ));
    await tester.pump();
    expect(find.byType(Rive), findsOneWidget);
  }

  Color backdrop(WidgetTester tester) {
    final decoration = tester.widget<DecoratedBox>(find.descendant(
      of: find.byType(SnakeCharacter),
      matching: find.byType(DecoratedBox),
    )).decoration as BoxDecoration;
    return decoration.color!;
  }

  testWidgets('portrait fits its width and gives space back to the keyboard', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 800);
    addTearDown(tester.view.reset);
    final snake = SnakeController();
    await showSnake(tester, snake);
    final fullHeight = tester.getSize(find.byType(Rive)).height;
    expect(fullHeight, greaterThan(250));

    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pump();
    final compact = tester.getSize(find.byType(Rive)).height;
    expect(compact, inInclusiveRange(64, 150));
    tester.view.resetViewInsets();
    await tester.pump();
    expect(tester.getSize(find.byType(Rive)).height, fullHeight);
    await showSnake(tester, snake, width: 160);
    expect(tester.getSize(find.byType(Rive)), const Size.square(160));
  });

  testWidgets('touch and hover respond locally and preserve password focus', (tester) async {
    final snake = SnakeController();
    final focus = FocusNode();
    addTearDown(focus.dispose);
    focus.addListener(() => snake.fieldsChanged(
      focusedEmail: '', passwordFocused: focus.hasFocus, passwordVisible: false,
    ));
    await showSnake(tester, snake, fieldFocus: focus);
    await tester.tap(find.byType(TextField));
    await tester.pump();
    final original = backdrop(tester);
    final portrait = find.bySemanticsLabel('Ball python');
    await tester.tap(portrait);
    await tester.pump();
    expect(backdrop(tester), isNot(original));
    expect(snake.mood, SnakeMood.hideEyes);
    expect(focus.hasFocus, isTrue);
    await tester.pump(const Duration(milliseconds: 400));
    expect(backdrop(tester), original);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(portrait));
    await tester.pump();
    expect(backdrop(tester), isNot(original));
    snake.fieldsChanged(focusedEmail: '', passwordFocused: true, passwordVisible: true);
    await mouse.down(tester.getCenter(portrait));
    await mouse.up();
    expect(focus.hasFocus, isTrue);
    expect(snake.isPasswordVisible, isTrue);
    await mouse.removePointer();
    await tester.pump(const Duration(milliseconds: 400));
    expect(backdrop(tester), original);
  });

  testWidgets('login results survive feedback and its expiry', (tester) async {
    final snake = SnakeController()..beginLogin();
    await showSnake(tester, snake);
    final portrait = find.byType(Rive);
    await tester.tap(portrait);
    expect(snake.isLoading, isTrue);
    snake.fail();
    await tester.pump(const Duration(milliseconds: 400));
    expect(snake.hasError, isTrue);
    snake.fail(disconnected: true);
    await tester.tap(portrait);
    expect(snake.isConnected, isFalse);
    snake.succeed();
    await tester.pump(const Duration(milliseconds: 400));
    expect(snake.isSuccess, isTrue);
    expect(snake.mood, SnakeMood.idle);
  });

  testWidgets('reduced motion uses a paused Rive pose with static feedback', (tester) async {
    final snake = SnakeController();
    await showSnake(tester, snake);
    final portrait = find.byType(Rive);
    final animated = tester.widget<Rive>(portrait).artboard;
    await showSnake(tester, snake, reducedMotion: true);
    final still = tester.widget<Rive>(portrait).artboard;
    expect(still.isPlaying, isFalse);
    expect(still.animationControllers, isEmpty);
    expect(TickerMode.valuesOf(tester.element(portrait)).enabled, isFalse);
    final original = backdrop(tester);
    await tester.tap(portrait);
    await tester.pump();
    expect(backdrop(tester), isNot(original));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(backdrop(tester), original);
    await showSnake(tester, snake);
    expect(tester.widget<Rive>(portrait).artboard, same(animated));
    expect(TickerMode.valuesOf(tester.element(portrait)).enabled, isTrue);
  });
}
