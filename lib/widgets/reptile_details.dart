import 'package:flutter/material.dart';
import 'package:login_rive_animation/models/reptile.dart';
import 'package:login_rive_animation/theme/app_theme.dart';
import 'package:login_rive_animation/widgets/reptile_actions.dart';
import 'package:login_rive_animation/widgets/reptile_card.dart';

Future<void> showReptileDetails(
  BuildContext context,
  Reptile reptile,
  DateTime today, {
  required Future<void> Function() onChanged,
}) {
  final species = reptile.species;
  final age = reptile.ageLabel(today);
  final weight = reptile.weightGrams;
  final days = reptile.daysUntilFeeding(today);
  final details = {
    'Próxima comida': days <= 0
        ? 'Por alimentar'
        : 'En $days ${days == 1 ? 'día' : 'días'}',
    'Edad': ?age,
    if (weight != null) 'Peso': '${weight.round()} g',
    'Temperatura':
        '${species.minTemperature.round()}–${species.maxTemperature.round()} °C',
    'Humedad': '${species.minHumidity}–${species.maxHumidity} %',
    if (species.diet.trim().isNotEmpty) 'Dieta': species.diet,
    if (reptile.notes?.trim().isNotEmpty ?? false) 'Notas': reptile.notes!,
  };
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    constraints: const BoxConstraints(maxWidth: 600),
    builder: (context) => SingleChildScrollView(
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (reptile.imageUrl?.trim().isNotEmpty ?? false) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AspectRatio(aspectRatio: 16 / 9, child: ReptilePhoto(reptile: reptile)),
                ),
                const SizedBox(height: 16),
              ],
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        reptile.name,
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Cerrar ficha',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              Text(
                species.commonName,
                style: const TextStyle(fontSize: 17, color: AppColors.moss),
              ),
              Text(
                species.scientificName,
                style: const TextStyle(fontStyle: FontStyle.italic),
              ),
              const SizedBox(height: 14),
              for (final entry in details.entries) ...[
                const Divider(color: Color(0xFFE3E5DC)),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          entry.key,
                          style: const TextStyle(color: AppColors.muted),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          entry.value,
                          textAlign: TextAlign.end,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              ReptileActions(reptile: reptile, today: today, onChanged: onChanged),
            ],
          ),
        ),
      ),
    ),
  );
}
