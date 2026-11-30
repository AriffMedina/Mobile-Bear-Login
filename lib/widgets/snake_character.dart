import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:login_rive_animation/animation/snake_controller.dart';
import 'package:login_rive_animation/theme/app_theme.dart';
import 'package:rive/rive.dart';

class SnakeCharacter extends StatefulWidget {
  const SnakeCharacter({super.key, required this.controller});

  final SnakeController controller;

  @override
  State<SnakeCharacter> createState() => _SnakeCharacterState();
}

class _SnakeCharacterState extends State<SnakeCharacter> {
  late final Future<Artboard> _artboard = _load();
  Artboard? _loaded;
  late final Artboard _still = _sleepingPose(_loaded!);
  Timer? _tapFeedback;
  bool _hovered = false;
  bool _tapped = false;

  // A still with closed eyes also respects privacy when focus changes.
  Artboard _sleepingPose(Artboard source) {
    final still = source.instance();
    still.animationByName('sleep')!.animation.apply(0, coreContext: still.context);
    still.advance(0);
    still.pause();
    return still;
  }

  void _onTap() {
    _tapFeedback?.cancel();
    setState(() => _tapped = true);
    _tapFeedback = Timer(const Duration(milliseconds: 350), () {
      setState(() => _tapped = false);
    });
  }

  Future<Artboard> _load() async {
    final file = await RiveFile.asset('assets/snake.riv',
        bundle: DefaultAssetBundle.of(context));
    final artboard = file.artboardByName('Snake')?.instance();
    if (artboard == null) {
      throw const FormatException('Missing Snake artboard');
    }
    if (mounted) {
      widget.controller.attach(artboard);
      _loaded = artboard;
    }
    return artboard;
  }

  @override
  void didUpdateWidget(SnakeCharacter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    oldWidget.controller.detach();
    final artboard = _loaded;
    if (artboard != null) widget.controller.attach(artboard);
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    return MediaQuery.fromView(
      // Scaffold consumes the keyboard inset before laying out its scroll view.
      view: View.of(context),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final keyboard = MediaQuery.viewInsetsOf(context).bottom;
          final height = MediaQuery.heightOf(context) - keyboard;
          final size = math.min(
            constraints.biggest.shortestSide,
            (height * (keyboard > 0 ? .24 : .39)).clamp(64.0, 320.0),
          );
          return Center(
            child: SizedBox.square(
              dimension: size,
              child: FutureBuilder<Artboard>(
                future: _artboard,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    debugPrint('Snake asset: ${snapshot.error}');
                    return const Icon(Icons.pets_outlined,
                        color: AppColors.muted, semanticLabel: 'Personaje no disponible');
                  }
                  final artboard = snapshot.data;
                  if (artboard == null) return const SizedBox.shrink();
                  return _portrait(reducedMotion ? _still : artboard, reducedMotion);
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _portrait(Artboard artboard, bool reducedMotion) {
    final active = _hovered || _tapped;
    return Semantics(
      label: 'Pitón bola',
      image: true,
      child: TextFieldTapRegion(
        child: MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            excludeFromSemantics: true,
            behavior: HitTestBehavior.opaque,
            onTap: _onTap,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.sage.withValues(alpha: active ? .95 : .45),
              ),
              child: ClipRect(
                // The artwork occupies the central two thirds of its artboard.
                child: Transform.scale(
                  scale: 1.25,
                  child: TickerMode(
                    enabled: !reducedMotion,
                    child: Rive(artboard: artboard),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _tapFeedback?.cancel();
    widget.controller.detach();
    super.dispose();
  }
}
