import 'package:flutter_test/flutter_test.dart';
import 'package:login_rive_animation/services/photo_storage.dart';

void main() {
  group('photoMimeType', () {
    test('trusts an image type reported by the picker', () {
      expect(photoMimeType('IMG_1.HEIC', 'image/png'), 'image/png');
    });

    test('falls back to the extension when the picker reports nothing', () {
      expect(photoMimeType('gecko.PNG', null), 'image/png');
      expect(photoMimeType('gecko.webp', null), 'image/webp');
      expect(photoMimeType('gecko.jpeg', null), 'image/jpeg');
    });

    test('ignores non-image reported types', () {
      expect(photoMimeType('gecko.png', 'application/octet-stream'), 'image/png');
    });

    test('defaults to JPEG for unknown or missing extensions', () {
      expect(photoMimeType('camera_photo', null), 'image/jpeg');
    });
  });
}
