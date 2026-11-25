import 'package:flutter/material.dart';
import 'package:login_rive_animation/animation/snake_controller.dart';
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

  Future<Artboard> _load() async {
    final file = await RiveFile.asset('assets/snake.riv');
    final artboard = file.artboardByName('Snake')?.instance();
    if (artboard == null) {
      throw const FormatException('Missing Snake artboard');
    }
    _loaded = artboard;
    if (mounted) widget.controller.attach(artboard);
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
  Widget build(BuildContext context) => SizedBox(
    height: 200,
    width: double.infinity,
    child: FutureBuilder<Artboard>(
      future: _artboard,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Personaje no disponible'));
        }
        final artboard = snapshot.data;
        return artboard == null
            ? const SizedBox.shrink()
            : Semantics(
                label: 'Pitón bola',
                image: true,
                child: Rive(artboard: artboard, fit: BoxFit.contain),
              );
      },
    ),
  );

  @override
  void dispose() {
    widget.controller.detach();
    super.dispose();
  }
}
