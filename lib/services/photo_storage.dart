import 'dart:math';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:login_rive_animation/supabase_config.dart';

class PhotoUploadException implements Exception {
  const PhotoUploadException(this.statusCode);

  final int statusCode;

  @override
  String toString() => 'PhotoUploadException(HTTP $statusCode)';
}

/// Must stay in sync with `allowed_mime_types` in supabase/storage.sql.
const photoMaxBytes = 5 * 1024 * 1024;

/// The bucket only accepts JPEG, PNG and WebP. Pickers don't always report a
/// MIME type (Android often returns null), so fall back to the file extension.
String photoMimeType(String fileName, String? reported) {
  if (reported != null && reported.startsWith('image/')) return reported;
  final ext = fileName.split('.').last.toLowerCase();
  return switch (ext) {
    'png' => 'image/png',
    'webp' => 'image/webp',
    _ => 'image/jpeg',
  };
}

class PhotoStorage {
  static const _bucket = 'reptiles';
  static final _random = Random();

  /// Uploads [bytes] to the public bucket and returns their public URL.
  /// Every upload gets a fresh name because the bucket policy forbids overwrites.
  static Future<String> uploadReptilePhoto(Uint8List bytes, {required String mimeType}) async {
    final ext = switch (mimeType) {
      'image/png' => 'png',
      'image/webp' => 'webp',
      _ => 'jpg',
    };
    final path = 'photos/${DateTime.now().millisecondsSinceEpoch}-${_random.nextInt(1 << 30)}.$ext';
    final response = await http
        .post(
          Uri.parse('$supabaseUrl/storage/v1/object/$_bucket/$path'),
          headers: {
            'apikey': supabaseAnonKey,
            'Authorization': 'Bearer $supabaseAnonKey',
            'Content-Type': mimeType,
          },
          body: bytes,
        )
        .timeout(const Duration(seconds: 30));
    if (response.statusCode != 200) throw PhotoUploadException(response.statusCode);
    return '$supabaseUrl/storage/v1/object/public/$_bucket/$path';
  }
}
