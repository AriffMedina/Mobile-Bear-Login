import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:login_rive_animation/theme/app_theme.dart';
import 'package:login_rive_animation/widgets/screen_banner.dart';

/// Plain view of the signed-in account, so the badge renders without Firebase.
class ProfileInfo {
  const ProfileInfo({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.provider = 'password',
    this.createdAt,
    this.lastSignIn,
  });

  factory ProfileInfo.fromUser(User user) => ProfileInfo(
        uid: user.uid,
        email: user.email ?? '',
        displayName: user.displayName,
        photoUrl: user.photoURL,
        provider: user.providerData.isEmpty ? 'password' : user.providerData.first.providerId,
        createdAt: user.metadata.creationTime,
        lastSignIn: user.metadata.lastSignInTime,
      );

  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final String provider;
  final DateTime? createdAt;
  final DateTime? lastSignIn;

  /// Display name when set, otherwise the part of the email before the @.
  String get name {
    final display = displayName?.trim();
    if (display != null && display.isNotEmpty) return display;
    return email.split('@').first;
  }

  String get initials {
    final parts = name.split(RegExp(r'[\s._-]+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  String get providerLabel => provider == 'google.com' ? 'Google' : 'Email & password';
}

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

String formatDay(DateTime? date) {
  if (date == null) return 'Unknown';
  final local = date.toLocal();
  return '${_months[local.month - 1]} ${local.day}, ${local.year}';
}

/// The account "ID badge": banner with avatar, name and email, then the
/// account facts (sign-in method, dates, UID) in one card.
class ProfileBadge extends StatelessWidget {
  const ProfileBadge({super.key, required this.profile});

  final ProfileInfo profile;

  @override
  Widget build(BuildContext context) {
    final photo = profile.photoUrl;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenBanner(
          title: profile.name,
          subtitle: profile.email,
          leading: CircleAvatar(
            radius: 34,
            backgroundColor: AppColors.sage,
            foregroundImage: photo == null ? null : NetworkImage(photo),
            child: Text(
              profile.initials,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.moss),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            child: Column(
              children: [
                _Row(
                  icon: profile.provider == 'google.com' ? Icons.g_mobiledata_rounded : Icons.mail_outline_rounded,
                  label: 'Signed in with',
                  value: profile.providerLabel,
                ),
                _Row(icon: Icons.event_available_rounded, label: 'Member since', value: formatDay(profile.createdAt)),
                _Row(icon: Icons.login_rounded, label: 'Last sign-in', value: formatDay(profile.lastSignIn)),
                _Row(
                  icon: Icons.fingerprint_rounded,
                  label: 'UID',
                  value: profile.uid,
                  trailing: IconButton(
                    tooltip: 'Copy UID',
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: profile.uid));
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('UID copied')));
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, required this.value, this.trailing});

  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 22, color: AppColors.moss),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
                const SizedBox(height: 2),
                Text(value, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.ink)),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
