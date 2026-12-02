import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:login_rive_animation/models/reptile.dart';
import 'package:login_rive_animation/screens/assistant_screen.dart';
import 'package:login_rive_animation/screens/login_screen.dart';
import 'package:login_rive_animation/screens/reptile_form_screen.dart';
import 'package:login_rive_animation/screens/settings_screen.dart';
import 'package:login_rive_animation/services/herpetario_api.dart';
import 'package:login_rive_animation/theme/app_theme.dart';
import 'package:login_rive_animation/widgets/reptile_catalog.dart';
import 'package:login_rive_animation/widgets/status_view.dart';

class ReptilesScreen extends StatefulWidget {
  const ReptilesScreen({super.key});

  @override
  State<ReptilesScreen> createState() => _ReptilesScreenState();
}

class _ReptilesScreenState extends State<ReptilesScreen> {
  late Future<List<Reptile>> _reptiles = HerpetarioApi.fetchReptiles();

  Future<void> _reload() async {
    final next = HerpetarioApi.fetchReptiles();
    // Block body on purpose: an arrow would return the Future, and setState
    // asserts on that in debug before scheduling the rebuild, so nothing redraws.
    setState(() {
      _reptiles = next;
    });
    // FutureBuilder presents the error and a retry action on refresh failures.
    await next.then<void>(
      (_) {},
      onError: (Object error) {
        debugPrint('Reptiles request failed: $error');
      },
    );
  }

  Future<void> _addReptile() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const ReptileFormScreen()),
    );
    if (saved == true) await _reload();
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F8F3),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: false,
        backgroundColor: const Color(0xFFF9F8F3),
        titleSpacing: 20,
        title: const Row(
          children: [
            Icon(Icons.spa_rounded, color: AppColors.moss),
            SizedBox(width: 9),
            Flexible(
              child: Text(
                'Herpetario',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.7,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Actualizar catálogo',
            onPressed: _reload,
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: 'Assistant',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AssistantScreen()),
            ),
            icon: const Icon(Icons.auto_awesome_rounded),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
            icon: const Icon(Icons.account_circle_rounded),
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addReptile,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Agregar'),
      ),
      body: FutureBuilder<List<Reptile>>(
        future: _reptiles,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return StatusView(
              animation: ReptileAnimations.error,
              title: 'Servidor no disponible',
              message: 'Revisa tu conexión para volver a cargar el catálogo.',
              actionLabel: 'Reintentar',
              onAction: _reload,
            );
          }
          if (!snapshot.hasData) {
            return const StatusView(
              animation: ReptileAnimations.loading,
              title: 'Cargando el catálogo…',
            );
          }
          return ReptileCatalog(
            reptiles: snapshot.requireData,
            onRefresh: _reload,
          );
        },
      ),
    );
  }
}
