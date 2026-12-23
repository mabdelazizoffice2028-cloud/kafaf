import 'platform_service.dart';

/// Phone-side image cache: a remote product photo downloads once
/// into app-private storage, then every later open reads the local
/// file. The native side keys the file by a hash of the URL, so a
/// changed URL (new photo) downloads fresh and the old one is unused.
class ImageCacheService {
  static final _memo = <String, Future<String?>>{};
  static Future<String?> localPath(String url) =>
      _memo.putIfAbsent(url, () => PlatformService.cacheImage(url));
}
