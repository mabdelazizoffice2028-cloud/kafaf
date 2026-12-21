import 'package:flutter/services.dart';
class PlatformService {
  static const _ch = MethodChannel('kafaf/platform');
  static Future<String?> load() async {
    try { return await _ch.invokeMethod<String>('load'); }
    catch (_) { return null; }
  }
  static Future<void> save(String json) async {
    try { await _ch.invokeMethod('save', json); } catch (_) {}
  }
  static Future<void> openUrl(String url) async {
    try { await _ch.invokeMethod('openUrl', url); } catch (_) {}
  }
}
