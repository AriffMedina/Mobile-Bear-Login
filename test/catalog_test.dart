import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:login_rive_animation/models/reptile.dart';
import 'package:login_rive_animation/theme/app_theme.dart';
import 'package:login_rive_animation/widgets/reptile_catalog.dart';

Species species(int id, String common, String scientific) => Species(
  id: id,
  commonName: common,
  scientificName: scientific,
  feedingIntervalDays: 7,
  minTemperature: 25,
  maxTemperature: 30,
  minHumidity: 50,
  maxHumidity: 70,
  diet: 'Carnívoro',
);

Future<void> showCatalog(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  final python = species(1, 'Pitón bola', 'Python regius');
  final gecko = species(2, 'Gecko', 'Eublepharis macularius');
  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      home: Scaffold(
        body: ReptileCatalog(
          reptiles: [
            Reptile(
              id: 1,
              name: 'Nala',
              species: python,
              notes: 'Recinto azul',
            ),
            Reptile(
              id: 2,
              name: 'Sol',
              species: python,
              lastFeeding: DateTime.now(),
            ),
            Reptile(id: 3, name: 'Coco', species: gecko),
          ],
          onRefresh: () async {},
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('search combines with species and feeding filters and resets', (
    tester,
  ) async {
    await showCatalog(tester, const Size(1200, 850));
    final search = find.byType(TextField);
    await tester.enterText(search, ' nALa ');
    await tester.pump();
    expect(find.text('Nala'), findsOneWidget);
    expect(find.text('1 de 3'), findsOneWidget);
    await tester.enterText(search, ' REGIUS ');
    await tester.pump();
    expect(find.text('2 de 3'), findsOneWidget);
    await tester.tap(find.byTooltip('Filtrar por especie'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pitón bola').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Borrar búsqueda'));
    await tester.pumpAndSettle();
    expect(find.text('2 de 3'), findsOneWidget);
    await tester.tap(find.text('Por alimentar (2)'));
    await tester.pumpAndSettle();
    expect(find.text('1 de 3'), findsOneWidget);
    expect(find.text('Nala'), findsOneWidget);
    await tester.enterText(search, 'Coco');
    await tester.pump();
    expect(find.text('No se encontraron ejemplares'), findsOneWidget);
    await tester.tap(find.text('Limpiar filtros'));
    await tester.pumpAndSettle();
    expect(find.text('3 de 3'), findsOneWidget);
    expect(find.text('Sol'), findsOneWidget);
    expect(find.text('Coco'), findsOneWidget);
  });

  testWidgets('opens the specimen care sheet on a narrow screen and returns', (
    tester,
  ) async {
    await showCatalog(tester, const Size(320, 680));
    await tester.ensureVisible(find.text('Nala'));
    await tester.tap(find.text('Nala'));
    await tester.pumpAndSettle();
    expect(find.text('Humedad'), findsOneWidget);
    expect(find.text('Recinto azul'), findsOneWidget);
    await tester.tap(find.byTooltip('Cerrar ficha'));
    await tester.pumpAndSettle();
    expect(find.text('Recinto azul'), findsNothing);
    expect(find.text('Nala'), findsOneWidget);
  });
}
