import 'dart:io';
import 'package:flutter/material.dart';
import '../core/texts/app_texts.dart';
import '../core/theme/app_colors.dart';
import '../data/services/image_cache_service.dart';

/// Full photo, original aspect, never cropped (contain only);
/// cached thumbnail (decode capped to display size), clear
/// placeholder when missing/broken, alt text for accessibility.
class ProductImage extends StatelessWidget {
  final String image;
  final double height;
  final String alt;
  const ProductImage(this.image,
      {super.key, this.height = 130, this.alt = ''});
  @override
  Widget build(BuildContext context) {
    final cacheW = (height * 3).round().clamp(120, 1024);
    Widget child;
    if (image.startsWith('http')) {
      // Cached on the phone after first download; no re-download
      // on later opens. Falls back to network only if caching fails.
      child = FutureBuilder<String?>(
        future: ImageCacheService.localPath(image),
        builder: (_, snap) {
          final path = snap.data;
          if (path != null && path.isNotEmpty) {
            return Image.file(File(path), height: height,
              width: double.infinity, fit: BoxFit.contain,
              cacheWidth: cacheW, semanticLabel: alt,
              errorBuilder: (_, __, ___) => _fallback(context));
          }
          if (snap.connectionState != ConnectionState.done) {
            return SizedBox(height: height,
              child: const ColoredBox(color: AppColors.beige));
          }
          return Image.network(image, height: height,
            width: double.infinity, fit: BoxFit.contain,
            cacheWidth: cacheW, semanticLabel: alt,
            errorBuilder: (_, __, ___) => _fallback(context));
        });
    } else if (image.startsWith('/')) {
      child = Image.file(File(image), height: height,
        width: double.infinity, fit: BoxFit.contain,
        cacheWidth: cacheW, semanticLabel: alt,
        errorBuilder: (_, __, ___) => _fallback(context));
    } else if (image.isEmpty) {
      child = _fallback(context);
    } else {
      child = Image.asset(image, height: height,
        width: double.infinity, fit: BoxFit.contain,
        cacheWidth: cacheW, semanticLabel: alt,
        errorBuilder: (_, __, ___) => _fallback(context));
    }
    return Semantics(label: alt, image: true,
        child: ColoredBox(color: AppColors.beige, child: child));
  }
  Widget _fallback(BuildContext context) => Container(
    height: height, color: AppColors.beige,
    child: Column(mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.image_not_supported_outlined,
            size: 36, color: AppColors.muted),
        Text(const Texts(true).t('noImageYet'),
            style: const TextStyle(color: AppColors.muted)),
      ]));
}
