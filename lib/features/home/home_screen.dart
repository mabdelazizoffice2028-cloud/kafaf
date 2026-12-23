import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../core/theme/app_colors.dart';
import '../../data/store/app_store.dart';
import '../../core/theme/responsive.dart';
import '../../widgets/bundle_card.dart';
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
      ..sort((a, b) => (store.productOrders[b.id] ?? b.sold)
        .compareTo(store.productOrders[a.id] ?? a.sold));
    return ListView(children: [
      HeroBanner(t, () => _openCatalog(context)),
      TrustStrip(store),
      SectionTitle(t.t('categories'), action: t.t('showAll'),
        onAction: () => _openCatalog(context)),
      CategoryRow(store.categories, store.arabic,
        (c) => _openCatalog(context, c.id)),
      SectionTitle(t.t('bundles')),
      SizedBox(height: 330, child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: store.bundles.length,
        itemBuilder: (_, i) => SizedBox(
          width: Responsive.isSmall(context) ? 240 : 280,
          child: BundleCard(store.bundles[i], store)))),
      if (store.recentlyViewed.isNotEmpty) ...[
        SectionTitle(t.t('recentlyViewed')),
        SizedBox(height: 250, child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: store.recentlyViewed.length,
          itemBuilder: (_, i) {
            final p = store.byId(store.recentlyViewed[i]);
            if (p == null) return const SizedBox();
            return SizedBox(width: 170, child: ProductCard(p, store, () =>
              Navigator.push(context, MaterialPageRoute(
                builder: (_) => ProductDetailScreen(store, p.id)))));
          })),
      ],
      SectionTitle(t.t('bestSellers'), action: t.t('showAll'),
        onAction: () => _openCatalog(context)),
      GridView.builder(
        shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: Responsive.gridColumns(context),
          crossAxisSpacing: 12, mainAxisSpacing: 12,
          childAspectRatio: Responsive.cardRatio(context)),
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
          Flexible(child: Text('${t.t('freeShip')} ${store.settings.freeShippingOver.toInt()} ${store.currency}', textAlign: TextAlign.center,
            style: const TextStyle(
            color: AppColors.goldLight, fontWeight: FontWeight.bold,
              fontSize: 16))),
        ])),
      const SizedBox(height: 70),
    ]);
  }
}
