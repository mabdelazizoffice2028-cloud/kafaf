import 'package:flutter/material.dart';
import '../core/config/app_config.dart';

/// The one Kafaf logo, used in header, splash, auth and about/story.
class KafafLogo extends StatelessWidget {
  final double size;
  const KafafLogo({super.key, this.size = 48});
  @override
  Widget build(BuildContext context) => Image.asset(
        AppConfig.logoAsset, width: size, height: size,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) =>
            Icon(Icons.eco, size: size));
}
