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
  diet: 'Carnivore',
);

Future<void> showCatalog(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  final python = species(1, 'Ball python', 'Python regius');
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
    expect(find.text('1 of 3'), findsOneWidget);
    await tester.enterText(search, ' REGIUS ');
    await tester.pump();
    expect(find.text('2 of 3'), findsOneWidget);
    await tester.tap(find.byTooltip('Filtrar por especie'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ball python').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('2 of 3'), findsOneWidget);
    await tester.tap(find.text('Due to eat (2)'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 3'), findsOneWidget);
    expect(find.text('Nala'), findsOneWidget);
    await tester.enterText(search, 'Coco');
    await tester.pump();
    expect(find.text('No reptiles found'), findsOneWidget);
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('3 of 3'), findsOneWidget);
    expect(find.text('Sol'), findsOneWidget);
    expect(find.text('Coco'), findsOneWidget);
  });

  testWidgets('opens the specimen care sheet on a narrow screen and returns', (
    tester,
  ) async {
    await showCatalog(tester, const Size(320, 680));
    // Tap the whole card: on a short viewport the name can sit below the fold.
    final card = find.ancestor(of: find.text('Nala'), matching: find.byType(InkWell)).first;
    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(find.text('Humidity'), findsOneWidget);
    expect(find.text('Recinto azul'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Recinto azul'), findsNothing);
    expect(find.text('Nala'), findsOneWidget);
  });
}
