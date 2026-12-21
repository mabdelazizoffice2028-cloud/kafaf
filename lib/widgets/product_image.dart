import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
class ProductImage extends StatelessWidget {
  final String image;
  final double height;
  const ProductImage(this.image, {super.key, this.height = 130});
  @override
  Widget build(BuildContext context) {
    if (image.startsWith('http')) {
      return Image.network(image, height: height, width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _fallback());
    }
    if (image.isEmpty) return _fallback();
    return Image.asset(image, height: height, width: double.infinity,
      fit: BoxFit.cover, errorBuilder: (_, __, ___) => _fallback());
  }
  Widget _fallback() => Container(height: height, color: AppColors.beige,
    child: const Center(child: Text('🍯', style: TextStyle(fontSize: 48))));
}
