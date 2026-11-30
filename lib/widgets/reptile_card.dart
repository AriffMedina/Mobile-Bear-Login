import 'package:flutter/material.dart';
import 'package:login_rive_animation/models/reptile.dart';
import 'package:login_rive_animation/theme/app_theme.dart';
import 'package:login_rive_animation/widgets/reptile_details.dart';

class ReptileCard extends StatelessWidget {
  const ReptileCard({
    super.key,
    required this.reptile,
    required this.today,
    required this.onChanged,
  });

  final Reptile reptile;
  final DateTime today;
  // Called after the owner feeds, edits or deletes it, so the catalog reloads.
  final Future<void> Function() onChanged;

  @override
  Widget build(BuildContext context) {
    final due = reptile.daysUntilFeeding(today);
    final nextMeal = due <= 0
        ? 'Por alimentar'
        : due == 1
        ? 'Come mañana'
        : 'Come en $due días';
    final age = reptile.ageLabel(today);
    final weight = reptile.weightGrams;
    final traits = [
      ?age,
      if (weight != null) '${weight.round()} g',
      '${reptile.species.minTemperature.round()}–${reptile.species.maxTemperature.round()} °C',
    ];
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE2E3D9)),
      ),
      child: InkWell(
        onTap: () => showReptileDetails(context, reptile, today, onChanged: onChanged),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1.95,
                  child: ReptilePhoto(reptile: reptile),
                ),
                Positioned(
                  left: 10,
                  bottom: 10,
                  right: 10,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: due <= 0
                            ? const Color(0xFFFFE9BB)
                            : const Color(0xFFECF5DB),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Text(
                          nextMeal,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: due <= 0
                                ? const Color(0xFF604015)
                                : AppColors.moss,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reptile.species.commonName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.moss,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    reptile.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 23,
                      height: 1.15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -.7,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    reptile.species.scientificName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontStyle: FontStyle.italic,
                      fontSize: 13,
                      color: AppColors.muted,
                    ),
                  ),
                  const Divider(height: 20, color: Color(0xFFE9E9E0)),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          traits.join('  ·  '),
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.arrow_outward_rounded,
                        size: 16,
                        color: AppColors.moss,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReptilePhoto extends StatelessWidget {
  const ReptilePhoto({super.key, required this.reptile});
  final Reptile reptile;

  @override
  Widget build(BuildContext context) {
    const missing = ColoredBox(
      color: Color(0xFFE8EBDD),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.hide_image_outlined, color: Color(0xFF657058), size: 24),
            SizedBox(height: 3),
            Text(
              'Sin fotografía',
              style: TextStyle(fontSize: 12, color: Color(0xFF53614C)),
            ),
          ],
        ),
      ),
    );
    final url = reptile.imageUrl?.trim();
    if (url == null || url.isEmpty) return missing;
    return Image.network(
      url,
      fit: BoxFit.cover,
      semanticLabel: 'Fotografía de ${reptile.name}',
      errorBuilder: (_, _, _) => missing,
    );
  }
}
