import 'package:flutter/material.dart';
import '../../core/config/app_config.dart';
import '../../core/texts/app_texts.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_orders.dart';
import '../../widgets/product_image.dart';
import 'product_form.dart';
class AdminProducts extends StatelessWidget {
  final AppStore store;
  const AdminProducts(this.store, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => Navigator.push(context,
        MaterialPageRoute(builder: (_) => ProductForm(store))),
      icon: const Icon(Icons.add),
      label: Text(Texts(store.arabic).t('newProduct'))),
    body: ListView.builder(padding: const EdgeInsets.all(12),
      itemCount: store.products.length, itemBuilder: (_, i) {
        final p = store.products[i];
        return Card(child: ListTile(
          leading: SizedBox(width: 52, child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: ProductImage(p.image, height: 52))),
          title: Text(p.nameAr,
            style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('${p.price.toInt()} ${AppConfig.currencyAr}'
            ' • ${Texts(store.arabic).t('stockLabel')}: ${p.stock}'),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            Switch(value: p.active, onChanged: (v) =>
              store.upsertProduct(p.copyWith(active: v))),
            IconButton(icon: const Icon(Icons.edit),
              onPressed: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => ProductForm(store, existing: p)))),
          ])));
      }));
}
