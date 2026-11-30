import 'package:flutter/material.dart';

class LoginFields extends StatelessWidget {
  const LoginFields({
    super.key,
    required this.emailController,
    required this.passwordController,
    required this.emailFocus,
    required this.passwordFocus,
    required this.obscure,
    required this.enabled,
    required this.onEdited,
    required this.onVisibilityToggle,
    this.emailError,
    this.passwordError,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final FocusNode emailFocus;
  final FocusNode passwordFocus;
  final bool obscure;
  final bool enabled;
  final VoidCallback onEdited;
  final VoidCallback onVisibilityToggle;
  final String? emailError;
  final String? passwordError;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      //4.8 Vincular el controller del email.
      TextField(
        controller: emailController,
        focusNode: emailFocus,
        enabled: enabled,
        onChanged: (_) => onEdited(),
        decoration: InputDecoration(
          errorText: emailError,
          hintText: 'Email',
          prefixIcon: const Icon(Icons.email),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      const SizedBox(height: 10),
      TextField(
        //4.9 Vincular el controller y el foco de la contraseña.
        controller: passwordController,
        focusNode: passwordFocus,
        enabled: enabled,
        onChanged: (_) => onEdited(),
        obscureText: obscure,
        decoration: InputDecoration(
          errorText: passwordError,
          hintText: 'Password',
          prefixIcon: const Icon(Icons.lock),
          suffixIcon: IconButton(
            onPressed: enabled ? onVisibilityToggle : null,
            tooltip: obscure ? 'Mostrar contraseña' : 'Ocultar contraseña',
            icon: Icon(obscure ? Icons.visibility : Icons.visibility_off),
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    ],
  );
}
