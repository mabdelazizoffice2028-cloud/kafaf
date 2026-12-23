import 'package:flutter/services.dart';
/// Platform bridge only. Every call is safe: failures never crash the app.
class PlatformService {
  static const _ch = MethodChannel('kafaf/platform');
  static Future<String?> load() async {
    try { return await _ch.invokeMethod<String>('load'); }
    catch (_) { return null; }
  }
  static Future<void> save(String json) async {
    try { await _ch.invokeMethod('save', json); } catch (_) {}
  }
  static Future<bool> openUrl(String url) async {
    try {
      await _ch.invokeMethod('openUrl', url);
      return true;
    } catch (_) { return false; }
  }
  /// Attach a product photo from gallery/camera. Native side compresses
  /// (max 800px, JPEG 72) before saving, so uploads stay small into app-private storage and returns its path,
  /// or null when the owner cancels. Never throws.
  static Future<String?> pickProductImage({bool camera = false}) async {
    try {
      return await _ch.invokeMethod<String>('pickImage', camera);
    } catch (_) { return null; }
  }
  /// Download a remote image once into app-private cache and return
  /// its local path; later calls return the cached file, no network.
  static Future<String?> cacheImage(String url) async {
    try {
      return await _ch.invokeMethod<String>('cacheImage', url);
    } catch (_) { return null; }
  }
  static Future<void> copy(String text) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
    } catch (_) {}
  }
}
