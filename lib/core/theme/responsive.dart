import 'package:flutter/material.dart';
/// Responsive rules only: breakpoints, grid columns, safe text scaling.
class Responsive {
  static double width(BuildContext c) => MediaQuery.sizeOf(c).width;
  static bool isSmall(BuildContext c) => width(c) < 360;
  static bool isLarge(BuildContext c) => width(c) >= 600;
  static int gridColumns(BuildContext c) {
    final w = width(c);
    if (w >= 900) return 4;
    if (w >= 600) return 3;
    if (w < 330) return 1;
    return 2;
  }
  static double cardRatio(BuildContext c) =>
      isSmall(c) ? 0.66 : (isLarge(c) ? 0.78 : 0.72);
  static double pagePad(BuildContext c) => isSmall(c) ? 10 : 16;
  static TextScaler textScaler(BuildContext c, double userScale) {
    final system = MediaQuery.textScalerOf(c).scale(1);
    final total = (system * userScale).clamp(0.9, 1.35);
    return TextScaler.linear(total.toDouble());
  }
}
