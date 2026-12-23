import 'dart:io';

/// File logic only (no UI/texts/colours): content fingerprint used to
/// detect the same photo uploaded twice, whatever its file name is.
class ImageFileService {
  static int sizeOf(String path) {
    try {
      return path.startsWith('/') ? File(path).lengthSync() : 0;
    } catch (_) { return 0; }
  }
  static String fingerprint(String path) {
    try {
      if (!path.startsWith('/')) return '';
      final bytes = File(path).readAsBytesSync();
      var h1 = 0x811c9dc5, h2 = 5381;
      for (final b in bytes) {
        h1 = ((h1 ^ b) * 0x01000193) & 0xffffffff;
        h2 = (((h2 << 5) + h2) ^ b) & 0xffffffff;
      }
      return '${bytes.length}-'
          '${h1.toRadixString(16)}${h2.toRadixString(16)}';
    } catch (_) {
      return '';
    }
  }
}
