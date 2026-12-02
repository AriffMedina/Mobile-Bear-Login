import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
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
  // OWASP: one message for any login failure. Saying which field failed
  // would reveal whether the email exists (account enumeration).
  static const _invalidCredentials =
      'Invalid credentials. Check your email and password.';

  final _snake = SnakeController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  bool _obscure = true;
  bool _isLoading = false;
  StreamSubscription<List<ConnectivityResult>>? _network;

  @override
  void initState() {
    super.initState();
    _emailFocus.addListener(_syncFields);
    _passwordFocus.addListener(_syncFields);
    final connectivity = Connectivity();
    var receivedUpdate = false;
    _network = connectivity.onConnectivityChanged.listen((results) {
      receivedUpdate = true;
      _updateNetwork(results);
    }, onError: (Object error) => debugPrint('Connectivity: $error'));
    connectivity.checkConnectivity().then((results) {
      if (!receivedUpdate) _updateNetwork(results);
    }, onError: (Object error) => debugPrint('Connectivity: $error'));
  }

  void _updateNetwork(List<ConnectivityResult> results) {
    if (mounted) _snake.networkChanged(!results.contains(ConnectivityResult.none));
  }

  // The snake covers its eyes while the password is hidden and peeks when it is shown.
  void _syncFields() => _snake.fieldsChanged(
        focusedEmail: _emailFocus.hasFocus ? _emailCtrl.text : '',
        passwordFocused: _passwordFocus.hasFocus,
        passwordVisible: !_obscure,
      );

  void _toggleObscure() {
    setState(() => _obscure = !_obscure);
    _syncFields();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _onLogin() async {
    if (_isLoading) return;
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;
    FocusScope.of(context).unfocus();

    // Only check that they are not empty; the password rules live in sign-up.
    if (email.isEmpty || pass.isEmpty) {
      _snake.fail();
      _showMessage('Enter your email and password.');
      return;
    }

    setState(() => _isLoading = true);
    _snake.beginLogin();
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: pass);
      if (!mounted) return;
      await _celebrateAndEnter();
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuth error: ${e.code}');
      if (!mounted) return;
      // No network is not a credentials problem, and reveals nothing about the account.
      final offline = e.code == 'network-request-failed';
      _snake.fail(disconnected: offline);
      setState(() => _isLoading = false);
      _showMessage(offline
          ? 'No connection. Check your internet and try again.'
          : _invalidCredentials);
    }
  }

  Future<void> _celebrateAndEnter() async {
    _snake.succeed();
    // Let the success animation play before leaving the screen.
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const ReptilesScreen()),
    );
  }

  // Closing the Google window is a choice, not a failure.
  static const _googleCancelCodes = {
    'popup-closed-by-user',
    'cancelled-popup-request',
    'web-context-canceled',
    'canceled',
  };

  Future<void> _onGoogle() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    _snake.beginLogin();
    try {
      final provider = GoogleAuthProvider();
      // Web opens a popup; Android/iOS open Google in the system browser,
      // which needs the app's SHA-1 registered in Firebase.
      await (kIsWeb
          ? FirebaseAuth.instance.signInWithPopup(provider)
          : FirebaseAuth.instance.signInWithProvider(provider));
      if (!mounted) return;
      await _celebrateAndEnter();
    } on FirebaseAuthException catch (e) {
      debugPrint('Google sign-in error: ${e.code}');
      if (!mounted) return;
      setState(() => _isLoading = false);
      if (_googleCancelCodes.contains(e.code)) {
        _snake.cancelLogin();
        return;
      }
      final offline = e.code == 'network-request-failed';
      _snake.fail(disconnected: offline);
      _showMessage(offline
          ? 'No connection. Check your internet and try again.'
          : 'Could not sign in with Google. Try again.');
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
                emailFocus: _emailFocus,
                passwordFocus: _passwordFocus,
                obscure: _obscure,
                enabled: !_isLoading,
                // Typing again calms the snake down.
                onEdited: () {
                  _snake.clearError();
                  _syncFields();
                },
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
                    'Forgot your password?',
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
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _isLoading ? null : _onGoogle,
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                icon: const Icon(Icons.g_mobiledata_rounded, size: 30),
                label: const Text('Continue with Google'),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Don't have an account?"),
                  // push (not replacement) so the user can come back to login.
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SignUpScreen()),
                    ),
                    child: const Text(
                      'Sign up',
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
    _network?.cancel();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }
}
