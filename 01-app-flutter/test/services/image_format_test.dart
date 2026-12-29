import 'package:flutter_test/flutter_test.dart';
import 'package:urbanreport/services/image_format.dart';

void main() {
  test('detecta JPEG por su firma FF D8 FF', () {
    final bytes = [0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10];
    expect(imageMediaType(bytes).mimeType, 'image/jpeg');
  });

  test('detecta PNG por su firma 89 50 4E 47', () {
    final bytes = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
    expect(imageMediaType(bytes).mimeType, 'image/png');
  });

  test('detecta GIF por su firma GIF8', () {
    final bytes = [0x47, 0x49, 0x46, 0x38, 0x39, 0x61];
    expect(imageMediaType(bytes).mimeType, 'image/gif');
  });

  test('detecta WebP por RIFF....WEBP', () {
    final bytes = [
      0x52, 0x49, 0x46, 0x46, // "RIFF"
      0x00, 0x00, 0x00, 0x00, // tamaño (ignorado)
      0x57, 0x45, 0x42, 0x50, // "WEBP"
      0x56, 0x50, 0x38, 0x20,
    ];
    expect(imageMediaType(bytes).mimeType, 'image/webp');
  });

  test('cae a image/jpeg cuando no reconoce la firma', () {
    expect(imageMediaType([0x00, 0x01, 0x02]).mimeType, 'image/jpeg');
    expect(imageMediaType(const []).mimeType, 'image/jpeg');
  });
}
