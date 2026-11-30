// Flutter's browser test host serves static files from test/. Link or copy
// assets/snake.riv to test/assets/snake.riv before running this Chrome suite.
// On Windows, if /canvaskit/ returns 404, link test/canvaskit to the Flutter
// SDK's bin/cache/flutter_web_sdk/canvaskit directory for the run.
@TestOn('browser')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:login_rive_animation/animation/snake_controller.dart';
import 'package:rive/rive.dart';

void main() {
  late RiveFile file;
  setUpAll(() async {
    file = await RiveFile.network(
      Uri.base.resolve('/assets/snake.riv').toString(),
    );
  });

  testWidgets(
    'the shipped artboard provides ten animations and eight typed inputs',
    (tester) async {
      final board = file.artboardByName('Snake')!.instance();
      expect(
        board.animations.whereType<LinearAnimation>().map((a) => a.name),
        unorderedEquals([
          'idle',
          'hide_eyes',
          'peek',
          'angry',
          'loading',
          'success',
          'confused',
          'sad',
          'surprised',
          'sleep',
        ]),
      );
      final machine = StateMachineController.fromArtboard(
        board,
        'SnakeController',
      )!;
      addTearDown(machine.dispose);
      expect(machine.inputs.length, 8);
      for (final name in [
        'isPasswordVisible',
        'isLoading',
        'hasError',
        'isSuccess',
        'isConnected',
      ]) {
        expect(machine.getBoolInput(name), isNotNull, reason: name);
      }
      expect(machine.getNumberInput('mood'), isNotNull);
      expect(machine.getTriggerInput('triggerSuccess'), isNotNull);
      expect(machine.getTriggerInput('triggerError'), isNotNull);
    },
  );

  testWidgets(
    'late attach restores the latest result and drops obsolete events',
    (tester) async {
      final snake = SnakeController();
      addTearDown(snake.detach);
      StateMachineController attach() {
        final board = file.artboardByName('Snake')!.instance();
        snake.attach(board);
        return board.animationControllers
            .whereType<StateMachineController>()
            .single;
      }

      void lateFocus() => snake.fieldsChanged(
        focusedEmail: '',
        passwordFocused: true,
        passwordVisible: true,
      );
      snake.fail();
      lateFocus();
      final failed = attach();
      expect(failed.getBoolInput('hasError')!.value, isTrue);
      expect(failed.getTriggerInput('triggerError')!.value, isTrue);
      snake.clearError();
      expect(failed.getTriggerInput('triggerError')!.value, isFalse);
      snake.detach();
      snake.fail();
      snake.clearError();
      expect(attach().getTriggerInput('triggerError')!.value, isFalse);

      snake.detach();
      snake.beginLogin();
      lateFocus();
      expect(attach().getBoolInput('isLoading')!.value, isTrue);
      snake.detach();
      snake.fail(disconnected: true);
      lateFocus();
      expect(attach().getBoolInput('isConnected')!.value, isFalse);
      snake.detach();
      snake.beginLogin();
      snake.succeed();
      lateFocus();
      final success = attach();
      expect(success.getBoolInput('isSuccess')!.value, isTrue);
      expect(success.getTriggerInput('triggerSuccess')!.value, isTrue);
      expect(attach().getTriggerInput('triggerSuccess')!.value, isFalse);
    },
  );

  testWidgets(
    'the shipped Rive machine prioritizes login results over field input',
    (tester) async {
      final board = file.artboardByName('Snake')!.instance();
      final transitions = <String>[];
      final machine = StateMachineController.fromArtboard(
        board,
        'SnakeController',
        onStateChange: (_, state) => transitions.add(state),
      )!;
      board.addController(machine);
      addTearDown(() => board.removeController(machine));

      Future<void> expectTransition(String name) async {
        for (var i = 0; i < 30; i++) {
          board.advance(1 / 60);
        }
        tester.binding.scheduleFrame();
        await tester.pump();
        expect(transitions, contains(name));
        transitions.clear();
      }

      machine
          .getNumberInput('mood')!
          .change(SnakeMood.confused.index.toDouble());
      await expectTransition('confused');
      machine
          .getNumberInput('mood')!
          .change(SnakeMood.surprised.index.toDouble());
      await expectTransition('surprised');
      machine
          .getNumberInput('mood')!
          .change(SnakeMood.hideEyes.index.toDouble());
      await expectTransition('hide_eyes');
      machine.getBoolInput('isPasswordVisible')!.change(true);
      await expectTransition('peek');
      machine.getBoolInput('hasError')!.change(true);
      await expectTransition('angry');
      machine.getBoolInput('isConnected')!.change(false);
      await expectTransition('sad');
      machine.getBoolInput('isLoading')!.change(true);
      await expectTransition('loading');
      machine.getBoolInput('isSuccess')!.change(true);
      await expectTransition('success');
    },
  );
}
