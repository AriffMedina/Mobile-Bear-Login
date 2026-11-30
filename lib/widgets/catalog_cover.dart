import 'package:flutter/material.dart';

class CatalogCover extends StatelessWidget {
  const CatalogCover({super.key, required this.total, required this.species});

  final int total;
  final int species;

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 600;
    final inset = narrow ? 22.0 : 38.0;
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: ColoredBox(
        color: const Color(0xFF1B322B),
        child: Stack(
          children: [
            Positioned.fill(
              child: ExcludeSemantics(
                child: Image.asset(
                  'assets/catalog_cover.webp',
                  fit: BoxFit.cover,
                  alignment: const Alignment(.7, 0),
                ),
              ),
            ),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xF2172D24),
                      Color(0xB3193027),
                      Color(0x10152219),
                    ],
                    stops: [0, .42, 1],
                  ),
                ),
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: narrow ? 166 : 202),
              child: Padding(
                padding: EdgeInsets.all(inset),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        'Mi colección',
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontFamilyFallback: const ['serif'],
                          fontSize: narrow ? 40 : 54,
                          height: 1.05,
                          letterSpacing: -1.8,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '$total ${total == 1 ? 'ejemplar' : 'ejemplares'}   ·   $species ${species == 1 ? 'especie' : 'especies'}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFFF1F5E8),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
