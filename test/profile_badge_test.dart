import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:login_rive_animation/widgets/profile_badge.dart';

ProfileInfo profile({String? displayName, String provider = 'password'}) => ProfileInfo(
      uid: 'uid-123',
      email: 'ariff.medina@tecdesoftware.edu.mx',
      displayName: displayName,
      provider: provider,
      createdAt: DateTime(2026, 11, 24, 12),
      lastSignIn: DateTime(2026, 12, 1, 12),
    );

void main() {
  group('ProfileInfo', () {
    test('falls back to the email name and its initials', () {
      final p = profile();
      expect(p.name, 'ariff.medina');
      expect(p.initials, 'AM');
    });

    test('prefers the display name when present', () {
      final p = profile(displayName: 'Ariff Medina');
      expect(p.name, 'Ariff Medina');
      expect(p.initials, 'AM');
    });

    test('labels the sign-in provider', () {
      expect(profile(provider: 'google.com').providerLabel, 'Google');
      expect(profile().providerLabel, 'Email & password');
    });
  });

  test('formatDay renders a short date and handles null', () {
    expect(formatDay(DateTime(2026, 11, 24, 12)), 'Nov 24, 2026');
    expect(formatDay(null), 'Unknown');
  });

  testWidgets('badge shows email, UID and account dates', (tester) async {
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: ProfileBadge(profile: profile()))));
    expect(find.text('ariff.medina@tecdesoftware.edu.mx'), findsOneWidget);
    expect(find.text('uid-123'), findsOneWidget);
    expect(find.text('Nov 24, 2026'), findsOneWidget);
    expect(find.text('Dec 1, 2026'), findsOneWidget);
  });
}
