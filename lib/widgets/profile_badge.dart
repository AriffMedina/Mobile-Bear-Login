import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:login_rive_animation/theme/app_theme.dart';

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

/// The account "ID badge": avatar, name, email, sign-in method, dates and UID.
class ProfileBadge extends StatelessWidget {
  const ProfileBadge({super.key, required this.profile});

  final ProfileInfo profile;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final photo = profile.photoUrl;
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFE2E3D9)),
      ),
      child: Column(
        children: [
          Container(
            height: 64,
            decoration: const BoxDecoration(
              color: AppColors.moss,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            alignment: Alignment.center,
            child: const Text(
              'HERPETARIUM · KEEPER',
              style: TextStyle(color: Colors.white, letterSpacing: 2, fontWeight: FontWeight.w700),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: AppColors.sage,
                  foregroundImage: photo == null ? null : NetworkImage(photo),
                  child: Text(
                    profile.initials,
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.moss),
                  ),
                ),
                const SizedBox(height: 12),
                Text(profile.name, style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                Text(profile.email, style: text.bodyMedium?.copyWith(color: AppColors.muted)),
                const SizedBox(height: 10),
                Chip(
                  avatar: Icon(profile.provider == 'google.com' ? Icons.g_mobiledata_rounded : Icons.mail_outline_rounded),
                  label: Text(profile.providerLabel),
                ),
                const Divider(height: 28),
                _Row(label: 'Member since', value: formatDay(profile.createdAt)),
                _Row(label: 'Last sign-in', value: formatDay(profile.lastSignIn)),
                _Row(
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
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, this.trailing});

  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 110, child: Text(label, style: const TextStyle(color: AppColors.muted))),
          Expanded(
            child: Text(value, textAlign: TextAlign.end, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
