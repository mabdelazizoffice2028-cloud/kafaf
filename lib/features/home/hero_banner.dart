import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
class HeroBanner extends StatelessWidget {
  final Texts t;
  final VoidCallback onShop;
  const HeroBanner(this.t, this.onShop, {super.key});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      gradient: const LinearGradient(colors: [
        AppColors.oliveDark, AppColors.olive, AppColors.gold],
        begin: Alignment.topRight, end: Alignment.bottomLeft)),
    child: Padding(padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(t.t('heroTitle'), style: const TextStyle(
          fontFamily: titleFont, fontSize: 26, height: 1.3,
          fontWeight: FontWeight.bold, color: AppColors.white)),
        const SizedBox(height: 6),
        Text(t.t('heroSub'),
          style: const TextStyle(color: AppColors.beige, fontSize: 15)),
        const SizedBox(height: 14),
        ElevatedButton(onPressed: onShop,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.goldLight,
            foregroundColor: AppColors.brown,
            minimumSize: const Size(150, 48)),
          child: Text(t.t('shopNow'))),
      ])));
}
