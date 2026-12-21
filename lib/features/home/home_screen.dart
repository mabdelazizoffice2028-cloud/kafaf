import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../core/theme/app_colors.dart';
import '../../data/store/app_store.dart';
import '../../widgets/product_card.dart';
import '../../widgets/section_title.dart';
import '../catalog/catalog_screen.dart';
import '../catalog/product_detail_screen.dart';
import 'category_row.dart';
import 'hero_banner.dart';
import 'trust_strip.dart';
class HomeScreen extends StatelessWidget {
  final AppStore store;
  const HomeScreen(this.store, {super.key});
  void _openCatalog(BuildContext c, [String? cat]) => Navigator.push(c,
    MaterialPageRoute(builder: (_) => CatalogScreen(store, categoryId: cat)));
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    final best = store.products.where((p) => p.active).toList()
      ..sort((a, b) => b.sold.compareTo(a.sold));
    return ListView(children: [
      HeroBanner(t, () => _openCatalog(context)),
      TrustStrip(t),
      SectionTitle(t.t('categories'), action: t.t('showAll'),
        onAction: () => _openCatalog(context)),
      CategoryRow(store.categories, store.arabic,
        (c) => _openCatalog(context, c.id)),
      SectionTitle(t.t('bestSellers'), action: t.t('showAll'),
        onAction: () => _openCatalog(context)),
      GridView.builder(
        shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12,
          childAspectRatio: 0.72),
        itemCount: best.take(4).length,
        itemBuilder: (_, i) => ProductCard(best[i], store, () =>
          Navigator.push(context, MaterialPageRoute(
            builder: (_) => ProductDetailScreen(store, best[i].id))))),
      Container(margin: const EdgeInsets.all(16), padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.wood,
          borderRadius: BorderRadius.circular(16)),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.local_shipping, color: AppColors.goldLight),
          const SizedBox(width: 8),
          Text(t.t('freeShip'), style: const TextStyle(
            color: AppColors.goldLight, fontWeight: FontWeight.bold,
            fontSize: 16)),
        ])),
      const SizedBox(height: 70),
    ]);
  }
}
