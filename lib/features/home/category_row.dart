import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/category.dart';
class CategoryRow extends StatelessWidget {
  final List<Category> categories;
  final bool arabic;
  final void Function(Category) onTap;
  const CategoryRow(this.categories, this.arabic, this.onTap, {super.key});
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 104 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.4),
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: categories.length,
      separatorBuilder: (_, __) => const SizedBox(width: 10),
      itemBuilder: (_, i) {
        final c = categories[i];
        return InkWell(onTap: () => onTap(c),
          borderRadius: BorderRadius.circular(18),
          child: Container(width: 92,
            decoration: BoxDecoration(color: AppColors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.beige)),
            child: Column(mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(c.icon, style: const TextStyle(fontSize: 34)),
                const SizedBox(height: 6),
                Text(c.name(arabic), textAlign: TextAlign.center, maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold,
                    color: AppColors.brown, fontSize: 14)),
              ])));
      }));
}
