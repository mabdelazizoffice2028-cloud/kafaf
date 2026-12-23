import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/product.dart';
import '../../data/store/app_store.dart';
import '../../widgets/product_card.dart';
import 'product_detail_screen.dart';
/// Same-category products row on the detail page.
class RelatedProducts extends StatelessWidget {
  final AppStore store;
  final Product p;
  const RelatedProducts(this.store, this.p, {super.key});
  @override
  Widget build(BuildContext context) {
    final rel = store.products.where((e) => e.active &&
        e.categoryId == p.categoryId && e.id != p.id).toList();
    if (rel.isEmpty) return const SizedBox();
    final t = Texts(store.arabic);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 20),
      Text(t.t('related'), style: const TextStyle(
        fontSize: 20, fontWeight: FontWeight.bold,
        color: AppColors.brown)),
      const SizedBox(height: 10),
      SizedBox(height: 250, child: ListView.builder(
        scrollDirection: Axis.horizontal, itemCount: rel.length,
        itemBuilder: (_, i) => SizedBox(width: 170, child: Padding(
          padding: const EdgeInsetsDirectional.only(end: 12),
          child: ProductCard(rel[i], store, () => Navigator.push(
            context, MaterialPageRoute(builder: (_) =>
              ProductDetailScreen(store, rel[i].id)))))))),
    ]);
  }
}
