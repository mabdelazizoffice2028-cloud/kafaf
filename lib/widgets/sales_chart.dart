import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
/// Simple flexible bar chart (design only, data passed in).
class SalesChart extends StatelessWidget {
  final List<double> values;
  const SalesChart(this.values, {super.key});
  @override
  Widget build(BuildContext context) {
    final max = values.fold(0.0, (a, b) => b > a ? b : a);
    return SizedBox(height: 130, child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final v in values)
          Expanded(child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Column(mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(v.toInt().toString(),
                  style: const TextStyle(fontSize: 11,
                    color: AppColors.muted)),
                const SizedBox(height: 4),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  height: max == 0 ? 4 : 20 + 80 * (v / max),
                  decoration: BoxDecoration(
                    color: AppColors.olive,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(6)))),
              ]))),
      ]));
  }
}
