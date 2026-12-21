import 'package:flutter/material.dart';
import '../core/config/app_config.dart';
import '../core/texts/app_texts.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_design.dart';
import '../data/models/bundle.dart';
import '../data/store/app_store.dart';
import 'product_image.dart';
class BundleCard extends StatelessWidget {
  final Bundle bundle;
  final AppStore store;
  const BundleCard(this.bundle, this.store, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic), b = bundle;
    return Card(child: Padding(
      padding: const EdgeInsets.all(AppDesign.gap),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Flexible(child: ClipRRect(
          borderRadius: BorderRadius.circular(AppDesign.radiusChip),
          child: ProductImage(b.image, height: 90))),
        const SizedBox(height: AppDesign.gapSmall),
        Text(b.name(store.arabic), maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 17,
            fontWeight: FontWeight.bold, color: AppColors.brown)),
        Text(b.descAr, maxLines: 2, overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppColors.muted, fontSize: 13)),
        const SizedBox(height: 6),
        Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('${b.price.toInt()} ${AppConfig.currencyAr}',
              style: const TextStyle(fontSize: 18,
                fontWeight: FontWeight.bold, color: AppColors.oliveDark)),
            Text('${b.oldPrice.toInt()}',
              style: const TextStyle(color: AppColors.muted,
                decoration: TextDecoration.lineThrough)),
            Chip(label: Text('${t.t('bundleSave')} ${b.saving.toInt()}'),
              backgroundColor: AppColors.beige, side: BorderSide.none,
              visualDensity: VisualDensity.compact),
          ]),
        const SizedBox(height: AppDesign.gapSmall),
        SizedBox(width: double.infinity, child: ElevatedButton(
          onPressed: () {
            store.addBundle(b);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(t.t('added'))));
          },
          child: Text(t.t('addBundle')))),
      ])));
  }
}
