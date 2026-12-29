import 'package:http_parser/http_parser.dart';

MediaType imageMediaType(List<int> bytes) {
  if (_startsWith(bytes, const [0xFF, 0xD8, 0xFF])) {
    return MediaType('image', 'jpeg');
  }
  if (_startsWith(bytes, const [0x89, 0x50, 0x4E, 0x47])) {
    return MediaType('image', 'png');
  }
  if (_startsWith(bytes, const [0x47, 0x49, 0x46, 0x38])) {
    return MediaType('image', 'gif');
  }
  // WebP: "RIFF" en 0..3 y "WEBP" en 8..11.
  if (_startsWith(bytes, const [0x52, 0x49, 0x46, 0x46]) &&
      _matchesAt(bytes, 8, const [0x57, 0x45, 0x42, 0x50])) {
    return MediaType('image', 'webp');
  }
  // image_picker reencodea a JPEG cuando se usa imageQuality
  return MediaType('image', 'jpeg');
}

bool _startsWith(List<int> bytes, List<int> prefix) =>
    _matchesAt(bytes, 0, prefix);

bool _matchesAt(List<int> bytes, int offset, List<int> pattern) {
  if (bytes.length < offset + pattern.length) return false;
  for (var i = 0; i < pattern.length; i++) {
    if (bytes[offset + i] != pattern[i]) return false;
  }
  return true;
}
