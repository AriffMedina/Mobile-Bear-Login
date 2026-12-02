import 'package:flutter/material.dart';
import 'package:login_rive_animation/theme/app_theme.dart';

/// Header in the style of the catalog cover: forest photo, dark gradient and
/// display type, so secondary screens read as part of the same app.
class ScreenBanner extends StatelessWidget {
  const ScreenBanner({super.key, required this.title, this.subtitle, this.leading, this.child});

  final String title;
  final String? subtitle;

  /// Optional content above the title (e.g. an avatar).
  final Widget? leading;

  /// Optional content under the subtitle (e.g. an avatar row).
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 600;
    return ClipRRect(
      borderRadius: AppRadius.banner,
      child: ColoredBox(
        color: AppColors.forest,
        child: Stack(
          children: [
            Positioned.fill(
              child: ExcludeSemantics(
                child: Image.asset('assets/catalog_cover.webp', fit: BoxFit.cover, alignment: const Alignment(.7, 0)),
              ),
            ),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xF2172D24), Color(0xCC193027), Color(0x40152219)],
                    stops: [0, .5, 1],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(narrow ? 22 : 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (leading != null) ...[leading!, const SizedBox(height: 14)],
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: displayFont.copyWith(
                        fontSize: narrow ? 32 : 40,
                        letterSpacing: -1.4,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      subtitle!,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Color(0xFFF1F5E8)),
                    ),
                  ],
                  if (child != null) ...[const SizedBox(height: 18), child!],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Centered, width-capped scrolling column for single-purpose screens
/// (login, sign-up, settings, forms) so they don't stretch on web or tablets.
class FocusedColumn extends StatelessWidget {
  const FocusedColumn({super.key, required this.children, this.maxWidth = 460, this.centerVertically = true});

  final List<Widget> children;
  final double maxWidth;

  /// Auth screens sit in the middle; content screens like Settings start at the top.
  final bool centerVertically;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Align(
        alignment: centerVertically ? Alignment.center : Alignment.topCenter,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
          ),
        ),
      ),
    );
  }
}
