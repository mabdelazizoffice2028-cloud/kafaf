import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
class EmptyState extends StatelessWidget {
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;
  const EmptyState(this.text, {super.key, this.actionLabel, this.onAction});
  @override
  Widget build(BuildContext context) => Center(child: Padding(
    padding: const EdgeInsets.all(32),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Text('🍯', style: TextStyle(fontSize: 56)),
      const SizedBox(height: 12),
      Text(text, textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 17, color: AppColors.muted)),
      if (actionLabel != null && onAction != null) ...[
        const SizedBox(height: 16),
        ElevatedButton(onPressed: onAction, child: Text(actionLabel!)),
      ],
    ])));
}
