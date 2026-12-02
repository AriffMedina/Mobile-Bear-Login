import 'package:flutter/material.dart';
import 'package:login_rive_animation/models/reptile.dart';
import 'package:login_rive_animation/theme/app_theme.dart';
import 'package:login_rive_animation/widgets/voice_search_button.dart';

class CatalogFilters extends StatelessWidget {
  const CatalogFilters({
    super.key,
    required this.controller,
    required this.onSearch,
    required this.species,
    required this.selectedSpecies,
    required this.onSpecies,
    required this.dueOnly,
    required this.onDue,
    required this.dueCount,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSearch;
  final List<Species> species;
  final int? selectedSpecies;
  final ValueChanged<int?> onSpecies;
  final bool dueOnly;
  final ValueChanged<bool> onDue;
  final int dueCount;

  @override
  Widget build(BuildContext context) {
    final search = TextField(
      controller: controller,
      onChanged: onSearch,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Buscar por nombre o especie',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            VoiceSearchButton(
              onResult: (spoken) {
                controller.text = spoken;
                onSearch(spoken);
              },
            ),
            if (controller.text.isNotEmpty)
              IconButton(
                tooltip: 'Borrar búsqueda',
                icon: const Icon(Icons.close_rounded),
                onPressed: () {
                  controller.clear();
                  onSearch('');
                },
              ),
          ],
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFD9DDD0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFD9DDD0)),
        ),
      ),
    );
    final selected = species.where((s) => s.id == selectedSpecies).firstOrNull;
    final filters = Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        PopupMenuButton<Species?>(
          tooltip: 'Filtrar por especie',
          itemBuilder: (_) => [
            PopupMenuItem(
              onTap: () => onSpecies(null),
              child: const Text('Todas las especies'),
            ),
            for (final item in species)
              PopupMenuItem(value: item, child: Text(item.commonName)),
          ],
          onSelected: (s) {
            if (s != null) onSpecies(s.id);
          },
          child: Container(
            constraints: const BoxConstraints(minHeight: 46, maxWidth: 225),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: selected == null ? Colors.white : AppColors.sage,
              border: Border.all(color: const Color(0xFFDBDFD4)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    selected?.commonName ?? 'Especies',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
              ],
            ),
          ),
        ),
        FilterChip(
          avatar: dueOnly
              ? null
              : const Icon(Icons.restaurant_rounded, size: 16),
          label: Text('Por alimentar ($dueCount)'),
          selected: dueOnly,
          labelStyle: TextStyle(color: dueOnly ? Colors.white : AppColors.ink),
          onSelected: onDue,
          showCheckmark: true,
          checkmarkColor: Colors.white,
          side: const BorderSide(color: Color(0xFFDBDFD4)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth >= 840 &&
            MediaQuery.textScalerOf(context).scale(14) <= 17) {
          return Row(
            children: [
              Expanded(child: search),
              const SizedBox(width: 14),
              filters,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [search, const SizedBox(height: 9), filters],
        );
      },
    );
  }
}
