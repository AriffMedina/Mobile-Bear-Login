import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:login_rive_animation/models/reptile.dart';
import 'package:login_rive_animation/theme/app_theme.dart';
import 'package:login_rive_animation/widgets/catalog_cover.dart';
import 'package:login_rive_animation/widgets/catalog_filters.dart';
import 'package:login_rive_animation/widgets/reptile_card.dart';

class ReptileCatalog extends StatefulWidget {
  const ReptileCatalog({
    super.key,
    required this.reptiles,
    required this.onRefresh,
  });

  final List<Reptile> reptiles;
  final Future<void> Function() onRefresh;

  @override
  State<ReptileCatalog> createState() => _ReptileCatalogState();
}

class _ReptileCatalogState extends State<ReptileCatalog> {
  final _search = TextEditingController();
  String _query = '';
  int? _species;
  bool _dueOnly = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _reset() {
    _search.clear();
    setState(() {
      _query = '';
      _species = null;
      _dueOnly = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final all = widget.reptiles;
    final today = DateUtils.dateOnly(DateTime.now());
    final species = {
      for (final r in all) r.species.id: r.species,
    }.values.toList()..sort((a, b) => a.commonName.compareTo(b.commonName));
    final selected = species.any((s) => s.id == _species) ? _species : null;
    final visible = all
        .where(
          (r) =>
              (selected == null || selected == r.species.id) &&
              (!_dueOnly || r.isHungry(today)) &&
              '${r.name} ${r.species.commonName} ${r.species.scientificName}'
                  .toLowerCase()
                  .contains(_query),
        )
        .toList();
    return LayoutBuilder(
      builder: (context, box) {
        final margin = math.max(
          box.maxWidth < 600 ? 16.0 : 30.0,
          (box.maxWidth - 1200) / 2,
        );
        final contentWidth = box.maxWidth - margin * 2;
        final sizeFactor = MediaQuery.textScalerOf(context).scale(14) / 14;
        final columns =
            ((contentWidth + 16) / (math.max(1, sizeFactor) * 238 + 16))
                .floor()
                .clamp(1, 4);
        return RefreshIndicator(
          onRefresh: widget.onRefresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(margin, 8, margin, 16),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CatalogCover(total: all.length, species: species.length),
                      const SizedBox(height: 26),
                      CatalogFilters(
                        controller: _search,
                        onSearch: (s) =>
                            setState(() => _query = s.trim().toLowerCase()),
                        species: species,
                        selectedSpecies: selected,
                        onSpecies: (id) => setState(() => _species = id),
                        dueOnly: _dueOnly,
                        dueCount: all.where((r) => r.isHungry(today)).length,
                        onDue: (value) => setState(() => _dueOnly = value),
                      ),
                      const SizedBox(height: 22),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        children: [
                          Semantics(
                            header: true,
                            child: const Text(
                              'Ejemplares',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -.9,
                              ),
                            ),
                          ),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              '${visible.length} de ${all.length}',
                              style: const TextStyle(color: AppColors.muted),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (visible.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 24,
                      horizontal: 16,
                    ),
                    child: Column(
                      children: [
                        Icon(
                          all.isEmpty
                              ? Icons.spa_outlined
                              : Icons.search_off_rounded,
                          color: AppColors.moss,
                          size: 38,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          all.isEmpty
                              ? 'Tu colección aún está vacía'
                              : 'No se encontraron ejemplares',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        if (all.isNotEmpty)
                          TextButton(
                            onPressed: _reset,
                            child: const Text('Limpiar filtros'),
                          ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(margin, 0, margin, 24),
                  sliver: SliverList.builder(
                    itemCount: (visible.length / columns).ceil(),
                    itemBuilder: (_, row) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var col = 0; col < columns; col++) ...[
                            if (col > 0) const SizedBox(width: 16),
                            Expanded(
                              child: row * columns + col < visible.length
                                  ? ReptileCard(
                                      reptile: visible[row * columns + col],
                                      today: today,
                                      onChanged: widget.onRefresh,
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
