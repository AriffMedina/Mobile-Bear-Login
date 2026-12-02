import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:login_rive_animation/models/reptile.dart';

class HerpetarioApiException implements Exception {
  const HerpetarioApiException(this.statusCode);

  final int statusCode;

  @override
  String toString() => 'HerpetarioApiException(HTTP $statusCode)';
}

class HerpetarioApi {
  // Chrome reaches the host as localhost. A physical phone needs the computer's
  // LAN IP (run `ipconfig`); use http://10.0.2.2:8090 for the Android emulator.
  // Override per network without editing code:
  //   flutter run --dart-define=API_URL=http://<your-pc-ip>:8090
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: kIsWeb ? 'http://localhost:8090' : 'http://192.168.0.66:8090',
  );

  static const _jsonHeaders = {'Content-Type': 'application/json'};

  static Future<List<Reptile>> fetchReptiles() async {
    final body = await _send('GET', '/reptiles') as List<dynamic>;
    return body.map((json) => Reptile.fromJson(json as Map<String, dynamic>)).toList();
  }

  static Future<List<Species>> fetchSpecies() async {
    final body = await _send('GET', '/species') as List<dynamic>;
    return body.map((json) => Species.fromJson(json as Map<String, dynamic>)).toList()
      ..sort((a, b) => a.commonName.compareTo(b.commonName));
  }

  static Future<Reptile> createReptile(Map<String, dynamic> payload) async =>
      _reptile(await _send('POST', '/reptiles', payload));

  static Future<Reptile> updateReptile(int id, Map<String, dynamic> payload) async =>
      _reptile(await _send('PUT', '/reptiles/$id', payload));

  static Future<Reptile> feedReptile(int id) async =>
      _reptile(await _send('POST', '/reptiles/$id/feed'));

  static Future<void> deleteReptile(int id) => _send('DELETE', '/reptiles/$id');

  /// [messages] is the whole conversation as `{role: user|model, text}`;
  /// the backend grounds the answer on the collection and calls the AI provider.
  static Future<String> askAssistant(List<Map<String, String>> messages) async {
    final body = await _send('POST', '/assistant/chat', {'messages': messages}) as Map<String, dynamic>;
    return body['reply'] as String;
  }

  static Reptile _reptile(Object? json) => Reptile.fromJson(json as Map<String, dynamic>);

  static Future<Object?> _send(String method, String path, [Map<String, dynamic>? payload]) async {
    final uri = Uri.parse('$baseUrl$path');
    final body = payload == null ? null : jsonEncode(payload);
    final response = await switch (method) {
      'POST' => http.post(uri, headers: _jsonHeaders, body: body),
      'PUT' => http.put(uri, headers: _jsonHeaders, body: body),
      'DELETE' => http.delete(uri),
      _ => http.get(uri),
    }.timeout(const Duration(seconds: 8));
    if (response.statusCode >= 300) throw HerpetarioApiException(response.statusCode);
    if (response.bodyBytes.isEmpty) return null;
    // Spring sends JSON without a charset, so http would fall back to Latin-1
    // and break accents ("Pitón"). Decode the raw bytes as UTF-8 instead.
    return jsonDecode(utf8.decode(response.bodyBytes));
  }
}
