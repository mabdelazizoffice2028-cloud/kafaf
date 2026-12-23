import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../data/store/app_store.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/product_card.dart';
import '../../core/theme/responsive.dart';
import '../catalog/catalog_screen.dart';
import '../catalog/product_detail_screen.dart';
class FavoritesScreen extends StatelessWidget {
  final AppStore store;
  const FavoritesScreen(this.store, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    final items = store.products
        .where((p) => store.favorites.contains(p.id)).toList();
    if (items.isEmpty) return EmptyState(t.t('emptyFav'),
      actionLabel: t.t('browseProducts'),
      onAction: () => Navigator.push(context, MaterialPageRoute(
        builder: (_) => CatalogScreen(store))));
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: Responsive.gridColumns(context),
        crossAxisSpacing: 12, mainAxisSpacing: 12,
        childAspectRatio: Responsive.cardRatio(context)),
      itemCount: items.length,
      itemBuilder: (_, i) => ProductCard(items[i], store, () =>
        Navigator.push(context, MaterialPageRoute(
          builder: (_) => ProductDetailScreen(store, items[i].id)))));
  }
}
