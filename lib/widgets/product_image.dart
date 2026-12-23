import 'dart:io';
import 'package:flutter/material.dart';
import '../core/texts/app_texts.dart';
import '../core/theme/app_colors.dart';

/// Cached thumbnail (decode capped to display size), clear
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
      child = Image.network(image, height: height,
        width: double.infinity, fit: BoxFit.cover,
        cacheWidth: cacheW, semanticLabel: alt,
        errorBuilder: (_, __, ___) => _fallback(context));
    } else if (image.startsWith('/')) {
      child = Image.file(File(image), height: height,
        width: double.infinity, fit: BoxFit.cover,
        cacheWidth: cacheW, semanticLabel: alt,
        errorBuilder: (_, __, ___) => _fallback(context));
    } else if (image.isEmpty) {
      child = _fallback(context);
    } else {
      child = Image.asset(image, height: height,
        width: double.infinity, fit: BoxFit.cover,
        cacheWidth: cacheW, semanticLabel: alt,
        errorBuilder: (_, __, ___) => _fallback(context));
    }
    return Semantics(label: alt, image: true, child: child);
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
