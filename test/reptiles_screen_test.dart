import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:login_rive_animation/screens/reptiles_screen.dart';

Map<String, dynamic> tofuJson(String lastFeeding) => {
      'reptileId': 2,
      'name': 'Tofu',
      'speciesId': 1,
      'lastFeeding': lastFeeding,
      'species': {
        'speciesId': 1,
        'commonName': 'Gecko leopardo',
        'scientificName': 'Eublepharis macularius',
        'feedingIntervalDays': 2,
        'minTemperature': 24,
        'maxTemperature': 32,
        'minHumidity': 30,
        'maxHumidity': 40,
        'diet': 'Insectívoro',
      },
    };

String isoDay(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

void main() {
  // Regression: an arrow `setState(() => _reptiles = future)` returned the Future,
  // setState asserted in debug and the catalog never redrew after a refresh.
  testWidgets('refreshing redraws the catalog with the server data', (tester) async {
    var calls = 0;
    final client = MockClient((_) async {
      calls++;
      final lastFeeding = calls == 1 ? '2020-01-01' : isoDay(DateTime.now());
      return http.Response.bytes(utf8.encode(jsonEncode([tofuJson(lastFeeding)])), 200);
    });

    await http.runWithClient(() async {
      await tester.pumpWidget(const MaterialApp(home: ReptilesScreen()));
      await tester.pump(const Duration(seconds: 1));
      expect(find.textContaining('Come en'), findsNothing);

      await tester.tap(find.byTooltip('Actualizar catálogo'));
      await tester.pump(const Duration(seconds: 1));
      // One more frame: the response lands after the frame that started the request.
      await tester.pump();

      expect(calls, 2);
      // Fed today with a 2-day interval: the card now counts down instead of asking for food.
      expect(find.text('Come en 2 días'), findsOneWidget);
    }, () => client);
  });
}
