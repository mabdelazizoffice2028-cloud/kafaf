import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../core/theme/app_colors.dart';
class TrustStrip extends StatelessWidget {
  final Texts t;
  const TrustStrip(this.t, {super.key});
  @override
  Widget build(BuildContext context) {
    final items = [t.t('trust1'), t.t('trust2'), t.t('trust3'), t.t('trust4')];
    return SizedBox(height: 44, child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(width: 8),
      itemBuilder: (_, i) => Chip(
        avatar: const Icon(Icons.verified, size: 18, color: AppColors.olive),
        label: Text(items[i]),
        backgroundColor: AppColors.beige, side: BorderSide.none)));
  }
}
