import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/benefit_section.dart';
/// One expandable product-benefits card.
class BenefitCard extends StatelessWidget {
  final BenefitSection b;
  final Texts t;
  const BenefitCard(this.b, this.t, {super.key});
  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: ExpansionTile(
      leading: const Icon(Icons.spa, color: AppColors.olive),
      title: Text(b.title, style: const TextStyle(fontSize: 19,
        fontWeight: FontWeight.bold, color: AppColors.brown)),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sec(t.t('nutrition'), b.nutrition),
        _sec(t.t('uses'), b.uses),
        _sec(t.t('howUse'), b.howUse),
        _sec(t.t('warnings'), b.warnings),
      ]));
  Widget _sec(String title, String body) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 16,
          fontWeight: FontWeight.bold, color: AppColors.olive)),
        Text(body, style: const TextStyle(fontSize: 16, height: 1.7)),
      ]));
}
