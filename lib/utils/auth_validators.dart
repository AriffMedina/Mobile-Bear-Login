/// Sign-up rules. Only the registration screen shows field-level errors;
/// the login screen stays generic (OWASP account enumeration).
const institutionalDomain = 'tecdesoftware.edu.mx';

final _institutionalEmail = RegExp(r'^[^\s@]+@tecdesoftware\.edu\.mx$');

bool isInstitutionalEmail(String email) =>
    _institutionalEmail.hasMatch(email.trim().toLowerCase());

class PasswordRule {
  const PasswordRule(this.label, this.isMet);

  final String label;
  final bool Function(String password) isMet;
}

final passwordRules = <PasswordRule>[
  PasswordRule('At least 8 characters', (p) => p.length >= 8),
  PasswordRule('An uppercase letter', (p) => p.contains(RegExp('[A-Z]'))),
  PasswordRule('A lowercase letter', (p) => p.contains(RegExp('[a-z]'))),
  PasswordRule('A number', (p) => p.contains(RegExp(r'\d'))),
  PasswordRule('A symbol', (p) => p.contains(RegExp(r'[^A-Za-z0-9]'))),
];

bool isStrongPassword(String password) =>
    passwordRules.every((rule) => rule.isMet(password));

/// Specific messages are allowed at sign-up, where the user owns the email.
String signUpErrorMessage(String firebaseCode) => switch (firebaseCode) {
      'email-already-in-use' => 'That email already has an account.',
      'weak-password' => 'The password is too weak.',
      'invalid-email' => 'The email is not valid.',
      'network-request-failed' => 'No connection. Check your internet.',
      _ => 'Could not create the account. Try again.',
    };
