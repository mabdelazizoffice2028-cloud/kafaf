import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../core/theme/responsive.dart';
import '../../data/models/product.dart';
import '../../data/store/app_store.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/product_card.dart';
import 'product_detail_screen.dart';
class CatalogScreen extends StatefulWidget {
  final AppStore store;
  final String? categoryId;
  const CatalogScreen(this.store, {super.key, this.categoryId});
  @override State<CatalogScreen> createState() => _State();
}
class _State extends State<CatalogScreen> {
  String query = '', sort = 'rating';
  String? cat;
  @override void initState() { super.initState(); cat = widget.categoryId; }
  List<Product> get items {
    var list = widget.store.products.where((p) => p.active &&
      (cat == null || p.categoryId == cat) &&
      (query.isEmpty || p.nameAr.contains(query) ||
       p.nameEn.toLowerCase().contains(query.toLowerCase()))).toList();
    if (sort == 'cheap') list.sort((a, b) => a.price.compareTo(b.price));
    if (sort == 'expensive') list.sort((a, b) => b.price.compareTo(a.price));
    if (sort == 'rating') list.sort((a, b) => b.rating.compareTo(a.rating));
    return list;
  }
  @override
  Widget build(BuildContext context) {
    final t = Texts(widget.store.arabic);
    return Scaffold(
      appBar: AppBar(title: Text(t.t('categories'))),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(16),
          child: TextField(onChanged: (v) => setState(() => query = v),
            decoration: InputDecoration(hintText: t.t('search'),
              prefixIcon: const Icon(Icons.search)))),
        SizedBox(height: 48, child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            ChoiceChip(label: Text(t.t('all')), selected: cat == null,
              onSelected: (_) => setState(() => cat = null)),
            for (final c in widget.store.categories) ...[
              const SizedBox(width: 8),
              ChoiceChip(label: Text(c.name(widget.store.arabic)),
                selected: cat == c.id,
                onSelected: (_) => setState(() => cat = c.id)),
            ],
            const SizedBox(width: 16),
            DropdownButton<String>(value: sort, underline: const SizedBox(),
              items: [
                DropdownMenuItem(value: 'cheap', child: Text(t.t('sortCheap'))),
                DropdownMenuItem(value: 'expensive',
                  child: Text(t.t('sortExpensive'))),
                DropdownMenuItem(value: 'rating',
                  child: Text(t.t('sortRating'))),
              ],
              onChanged: (v) => setState(() => sort = v ?? sort)),
          ])),
        Expanded(child: items.isEmpty
          ? EmptyState(t.t('errNoResults'))
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: Responsive.gridColumns(context),
                crossAxisSpacing: 12, mainAxisSpacing: 12,
                childAspectRatio: Responsive.cardRatio(context)),
              itemCount: items.length,
              itemBuilder: (_, i) => ProductCard(items[i], widget.store, () =>
                Navigator.push(context, MaterialPageRoute(builder: (_) =>
                  ProductDetailScreen(widget.store, items[i].id)))))),
      ]));
  }
}
