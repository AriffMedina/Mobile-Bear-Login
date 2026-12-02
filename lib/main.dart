import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:login_rive_animation/firebase_options.dart';
import 'package:login_rive_animation/screens/login_screen.dart';
import 'package:login_rive_animation/theme/app_theme.dart';

Future<void> main() async {
  // Required before any plugin call (Firebase) happens ahead of runApp.
  WidgetsFlutterBinding.ensureInitialized();
  // Web uses the gitignored firebase_options.dart; Android reads
  // android/app/google-services.json through the Google Services plugin.
  await Firebase.initializeApp(options: kIsWeb ? firebaseOptions : null);
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const LoginScreen()
    );
  }
}
