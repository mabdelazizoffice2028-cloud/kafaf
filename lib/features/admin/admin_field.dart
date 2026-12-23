import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_design.dart';

/// Compact admin field + section title (design only).
Widget adminField(TextEditingController c, String label,
    {bool number = false, int lines = 1}) => Padding(
  padding: const EdgeInsets.only(bottom: 10),
  child: TextField(controller: c, maxLines: lines,
    style: const TextStyle(fontSize: AppDesign.adminFont),
    keyboardType: number ? TextInputType.number : TextInputType.text,
    decoration: InputDecoration(labelText: label, isDense: true,
      labelStyle: const TextStyle(fontSize: AppDesign.adminFont))));
Widget adminTitle(String x) => Padding(
  padding: const EdgeInsets.fromLTRB(0, 14, 0, 8),
  child: Text(x, style: const TextStyle(
    fontSize: AppDesign.adminFontTitle, fontWeight: FontWeight.w700,
    color: AppColors.ink)));
Widget adminSwitch(String title, bool value, ValueChanged<bool> onChanged) =>
  SwitchListTile(value: value, onChanged: onChanged, dense: true,
    contentPadding: EdgeInsets.zero,
    title: Text(title,
      style: const TextStyle(fontSize: AppDesign.adminFont)));
