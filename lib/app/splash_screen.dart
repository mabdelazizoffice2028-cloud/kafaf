import 'package:flutter/material.dart';
import '../core/config/app_config.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../widgets/kafaf_logo.dart';

/// In-app splash: gold logo on dark wood, then the shop opens.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(
        backgroundColor: AppColors.wood,
        body: Center(child: Column(
          mainAxisSize: MainAxisSize.min, children: [
          KafafLogo(size: 200),
          SizedBox(height: 20),
          Text(AppConfig.appNameAr, style: TextStyle(
            fontFamily: titleFont, fontSize: 44,
            fontWeight: FontWeight.bold,
            color: AppColors.goldLight)),
          Text(AppConfig.sloganAr, style: TextStyle(
            fontSize: 17, color: AppColors.beige)),
        ])),
      );
}
