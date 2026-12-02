import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:login_rive_animation/screens/assistant_screen.dart';

void main() {
  testWidgets('a suggested question gets the assistant reply', (tester) async {
    Map<String, dynamic>? sent;
    final client = MockClient((request) async {
      sent = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response.bytes(utf8.encode(jsonEncode({'reply': 'Mango and Kaa are due today.'})), 200);
    });
    await http.runWithClient(() async {
      await tester.pumpWidget(const MaterialApp(home: AssistantScreen()));
      await tester.tap(find.text('Who needs to be fed today?'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();

      expect(find.text('Mango and Kaa are due today.'), findsOneWidget);
      expect(sent!['messages'], [
        {'role': 'user', 'text': 'Who needs to be fed today?'},
      ]);
    }, () => client);
  });

  testWidgets('a failed request keeps the question to retry', (tester) async {
    final client = MockClient((_) async => http.Response('', 503));
    await http.runWithClient(() async {
      await tester.pumpWidget(const MaterialApp(home: AssistantScreen()));
      await tester.enterText(find.byType(TextField), 'How warm for Yoda?');
      await tester.tap(find.byTooltip('Send'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();

      expect(find.text('The assistant is not available right now. Try again.'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'How warm for Yoda?'), findsOneWidget);
    }, () => client);
  });
}
