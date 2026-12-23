import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../core/theme/app_colors.dart';
import '../../data/seed/seed_benefits.dart';
import '../../data/store/app_store.dart';
import 'benefit_card.dart';
/// Benefits of our products: nutrition, practical uses, how to
/// use and warnings per product. Admin text overrides ready text.
class BenefitsScreen extends StatelessWidget {
  final AppStore store;
  const BenefitsScreen(this.store, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    final custom = store.settings.benefitsText.trim();
    return Scaffold(
      appBar: AppBar(title: Text(t.t('productBenefits'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(t.t('benefitsIntro'),
          style: const TextStyle(fontSize: 17, height: 1.6)),
        const SizedBox(height: 10),
        Card(color: AppColors.beige, child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            const Icon(Icons.info_outline, color: AppColors.brown),
            const SizedBox(width: 10),
            Expanded(child: Text(t.t('benefitsNote'),
              style: const TextStyle(fontSize: 15, height: 1.6))),
          ]))),
        const SizedBox(height: 14),
        if (custom.isNotEmpty)
          Text(custom,
            style: const TextStyle(fontSize: 17, height: 1.8))
        else
          for (final b in seedBenefits) BenefitCard(b, t),
      ]));
  }
}
