import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
class RatingStars extends StatelessWidget {
  final double rating;
  const RatingStars(this.rating, {super.key});
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min,
    children: [
      for (int i = 0; i < 5; i++)
        Icon(i < rating.round() ? Icons.star : Icons.star_border,
          size: 16, color: AppColors.honey),
      const SizedBox(width: 4),
      Text(rating.toStringAsFixed(1),
        style: const TextStyle(fontSize: 13, color: AppColors.muted)),
    ]);
}
