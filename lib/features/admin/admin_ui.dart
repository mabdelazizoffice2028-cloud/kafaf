import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_design.dart';

/// Admin design components only. Colours from theme, texts passed in.
class AdminSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;
  final Widget? action;
  const AdminSection({super.key, required this.title, required this.icon,
      required this.children, this.action});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: AppDesign.adminGap),
    padding: const EdgeInsets.all(AppDesign.adminPad),
    decoration: BoxDecoration(color: AppColors.card,
      borderRadius: BorderRadius.circular(AppDesign.adminRadius),
      border: Border.all(color: AppColors.beige)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(icon, size: AppDesign.adminIcon, color: AppColors.olive),
        const SizedBox(width: 8),
        Expanded(child: Text(title, style: const TextStyle(
          fontSize: AppDesign.adminFontTitle, fontWeight: FontWeight.w700,
          color: AppColors.ink))),
        if (action != null) action!,
      ]),
      const SizedBox(height: AppDesign.adminGap),
      ...children,
    ]));
}

class AdminKpi extends StatelessWidget {
  final String label, value;
  final IconData icon;
  const AdminKpi(this.label, this.value, this.icon, {super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(color: AppColors.card,
      borderRadius: BorderRadius.circular(AppDesign.adminRadius),
      border: Border.all(color: AppColors.beige)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center, children: [
      Row(children: [
        Icon(icon, size: 16, color: AppColors.honey),
        const SizedBox(width: 6),
        Expanded(child: Text(label, maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: AppDesign.adminFontSmall,
            color: AppColors.muted))),
      ]),
      const SizedBox(height: 4),
      Text(value, maxLines: 1, overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: AppDesign.adminFontKpi,
          fontWeight: FontWeight.w800, color: AppColors.ink)),
    ]));
}

class AdminNote extends StatelessWidget {
  final String text;
  final IconData icon;
  const AdminNote(this.text, {super.key, this.icon = Icons.info_outline});
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: AppColors.cream,
      borderRadius: BorderRadius.circular(AppDesign.adminRadius),
      border: Border.all(color: AppColors.beige)),
    child: Row(children: [
      Icon(icon, size: 20, color: AppColors.olive),
      const SizedBox(width: 8),
      Expanded(child: Text(text, style: const TextStyle(
        fontSize: AppDesign.adminFont, color: AppColors.ink))),
    ]));
}
