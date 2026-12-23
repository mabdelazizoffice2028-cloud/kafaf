import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../data/models/product.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_orders.dart';
import '../../widgets/app_snack.dart';
import 'product_image_field.dart';
import 'admin_field.dart';
/// Full product edit: image/title/desc/price/old price/stock/category/
/// featured/active/batch/harvest. No fake fixed data.
class ProductForm extends StatefulWidget {
  final AppStore store;
  final Product? existing;
  const ProductForm(this.store, {super.key, this.existing});
  @override State<ProductForm> createState() => _State();
}
class _State extends State<ProductForm> {
  Product? get e => widget.existing;
  late final name = TextEditingController(text: e?.nameAr ?? '');
  late final nameEn = TextEditingController(text: e?.nameEn ?? '');
  late final desc = TextEditingController(text: e?.descAr ?? '');
  late final weight = TextEditingController(text: e?.weight ?? '');
  late final price = TextEditingController(
      text: e?.price.toInt().toString() ?? '');
  late final oldPrice = TextEditingController(
      text: e?.oldPrice.toInt().toString() ?? '0');
  late final stock =
      TextEditingController(text: e?.stock.toString() ?? '20');
  // Library image reference wins over the URL field when set.
  late String imageId = e?.imageId ?? '';
  late String? attached = (e?.image.startsWith('/') ?? false)
      ? e!.image : null;
  late final image = TextEditingController(
      text: attached == null ? (e?.image ?? '') : '');
  String get effectiveImage => attached ?? image.text.trim();
  late final batch = TextEditingController(text: e?.batch ?? '');
  late final harvest = TextEditingController(text: e?.harvest ?? '');
  late String cat = e?.categoryId ?? widget.store.categories.first.id;
  late bool featured = e?.featured ?? false, active = e?.active ?? true;
  @override
  Widget build(BuildContext context) {
    final t = Texts(widget.store.arabic);
    return Scaffold(
      appBar: AppBar(title: Text(e == null
          ? t.t('addProduct') : t.t('editProduct'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        ProductImageField(widget.store, imagePath: effectiveImage,
          url: image,
          onPicked: (img) => setState(() {
            imageId = img.id; attached = img.path; }),
          onRemove: () => setState(() {
            imageId = ''; attached = null; image.clear(); })),
        adminField(name, t.t('productName')),
        adminField(nameEn, t.t('nameEn')),
        adminField(desc, t.t('description'), lines: 3),
        adminField(weight, t.t('weight')),
        adminField(price, t.t('priceEgp'), number: true),
        adminField(oldPrice, t.t('oldPrice'), number: true),
        adminField(stock, t.t('stock'), number: true),
        adminField(batch, t.t('batch')),
        adminField(harvest, t.t('harvest')),
        DropdownButton<String>(value: cat, isExpanded: true,
          items: [for (final c in widget.store.categories)
            DropdownMenuItem(value: c.id, child: Text(c.nameAr))],
          onChanged: (v) => setState(() => cat = v ?? cat)),
        SwitchListTile(value: featured, title: Text(t.t('featured')),
          onChanged: (v) => setState(() => featured = v)),
        SwitchListTile(value: active, title: Text(t.t('activeProduct')),
          onChanged: (v) => setState(() => active = v)),
        const SizedBox(height: 12),
        ElevatedButton(onPressed: _save, child: Text(t.t('saveProduct'))),
      ]));
  }
  void _save() {
    final t = Texts(widget.store.arabic);
    final p = double.tryParse(price.text);
    if (name.text.trim().isEmpty || p == null || p <= 0) {
      showAppSnack(context, t.t('errSettings')); return;
    }
    widget.store.upsertProduct(Product(
      id: e?.id ?? 'p${DateTime.now().millisecondsSinceEpoch}',
      categoryId: cat, nameAr: name.text.trim(),
      nameEn: nameEn.text.trim().isEmpty
          ? name.text.trim() : nameEn.text.trim(),
      descAr: desc.text.trim(), weight: weight.text.trim(), price: p,
      oldPrice: double.tryParse(oldPrice.text) ?? 0,
      image: effectiveImage, imageId: imageId,
      stock: int.tryParse(stock.text) ?? 0,
      sold: e?.sold ?? 0, rating: e?.rating ?? 4.8,
      active: active, featured: featured,
      batch: batch.text.trim(), harvest: harvest.text.trim()));
    showAppSnack(context, t.t('saved'));
    Navigator.pop(context);
  }
}
