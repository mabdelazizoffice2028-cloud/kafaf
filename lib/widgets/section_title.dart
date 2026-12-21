import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
class SectionTitle extends StatelessWidget {
  final String title, action;
  final VoidCallback? onAction;
  const SectionTitle(this.title, {super.key, this.action = '', this.onAction});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
    child: Row(children: [
      Expanded(child: Text(title, style: const TextStyle(
        fontFamily: titleFont, fontSize: 24, fontWeight: FontWeight.bold,
        color: AppColors.brown))),
      if (action.isNotEmpty)
        TextButton(onPressed: onAction, child: Text(action,
          style: const TextStyle(color: AppColors.olive, fontSize: 15))),
    ]));
}
