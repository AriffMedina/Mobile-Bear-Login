import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:login_rive_animation/models/reptile.dart';
import 'package:login_rive_animation/screens/reptile_form_screen.dart';
import 'package:login_rive_animation/widgets/reptile_actions.dart';

const speciesJson = {
  'speciesId': 2,
  'commonName': 'Pitón bola',
  'scientificName': 'Python regius',
  'feedingIntervalDays': 10,
  'minTemperature': 24,
  'maxTemperature': 32,
  'minHumidity': 50,
  'maxHumidity': 60,
  'diet': 'Carnívoro',
};

Reptile kaa() => Reptile.fromJson({
      'reptileId': 4,
      'name': 'Kaa',
      'speciesId': 2,
      'lastFeeding': '2026-11-10',
      'species': speciesJson,
    });

void main() {
  testWidgets('Editar opens the form with the reptile loaded', (tester) async {
    final client = MockClient((_) async =>
        http.Response.bytes(utf8.encode(jsonEncode([speciesJson])), 200));
    await http.runWithClient(() async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                builder: (_) => ReptileActions(
                  reptile: kaa(),
                  today: DateTime(2026, 11, 30),
                  onChanged: () async {},
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Editar'));
      await tester.pumpAndSettle();

      expect(find.byType(ReptileFormScreen), findsOneWidget);
      expect(find.text('Editar a Kaa'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Kaa'), findsOneWidget);
    }, () => client);
  });
}
