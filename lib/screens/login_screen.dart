import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:login_rive_animation/animation/snake_controller.dart';
import 'package:login_rive_animation/screens/reptiles_screen.dart';
import 'package:login_rive_animation/screens/sign_up_screen.dart';
import 'package:login_rive_animation/widgets/forgot_password_dialog.dart';
import 'package:login_rive_animation/widgets/login_fields.dart';
import 'package:login_rive_animation/widgets/snake_character.dart';

class LoginScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // OWASP: un solo mensaje para cualquier fallo de login. Decir qué campo
  // falló revelaría si el correo existe (enumeración de cuentas).
  static const _invalidCredentials =
      'Credenciales inválidas. Verifica tu correo y contraseña.';

  final _snake = SnakeController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _passwordFocus = FocusNode();
  bool _obscure = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _passwordFocus.addListener(_syncPassword);
  }

  // La serpiente se tapa los ojos con la contraseña oculta y se asoma si se muestra.
  void _syncPassword() => _snake.passwordChanged(
        focused: _passwordFocus.hasFocus,
        visible: !_obscure,
      );

  void _toggleObscure() {
    setState(() => _obscure = !_obscure);
    _syncPassword();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _onLogin() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;
    FocusScope.of(context).unfocus();

    // Solo se valida que no estén vacíos; las reglas viven en el registro.
    if (email.isEmpty || pass.isEmpty) {
      _snake.fail();
      _showMessage('Ingresa tu correo y contraseña.');
      return;
    }

    setState(() => _isLoading = true);
    _snake.beginLogin();
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: pass);
      if (!mounted) return;
      _snake.succeed();
      // Deja que la animación de éxito se vea antes de salir de la pantalla.
      await Future.delayed(const Duration(milliseconds: 1500));
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ReptilesScreen()),
      );
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuth error: ${e.code}');
      if (!mounted) return;
      // Sin red no es un problema de credenciales, y no revela nada de la cuenta.
      final offline = e.code == 'network-request-failed';
      _snake.fail(disconnected: offline);
      setState(() => _isLoading = false);
      _showMessage(offline
          ? 'Sin conexión. Revisa tu internet e inténtalo de nuevo.'
          : _invalidCredentials);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              SnakeCharacter(controller: _snake),
              const SizedBox(height: 10),
              LoginFields(
                emailController: _emailCtrl,
                passwordController: _passCtrl,
                passwordFocus: _passwordFocus,
                obscure: _obscure,
                enabled: !_isLoading,
                // Al volver a escribir, la serpiente deja de estar enojada.
                onEdited: _snake.clearError,
                onVisibilityToggle: _toggleObscure,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => showForgotPasswordDialog(
                    context,
                    initialEmail: _emailCtrl.text.trim(),
                  ),
                  child: const Text(
                    '¿Olvidaste tu contraseña?',
                    style: TextStyle(decoration: TextDecoration.underline),
                  ),
                ),
              ),
              FilledButton(
                onPressed: _isLoading ? null : _onLogin,
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                child: _isLoading
                    ? const SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                      )
                    : const Text('Login'),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('¿No tienes una cuenta?'),
                  // push (no replacement) para poder regresar al login.
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SignUpScreen()),
                    ),
                    child: const Text(
                      'Register',
                      style: TextStyle(fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _passwordFocus.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }
}
