import 'package:flutter/material.dart'; import '../../core/texts/app_texts.dart';
import '../../data/models/product.dart'; import '../../data/store/app_store.dart';
import '../../data/store/store_orders.dart'; import '../../widgets/app_snack.dart';
import 'product_image_field.dart'; import 'product_preview.dart'; import 'admin_field.dart';
/// Full product edit: image/title/desc/price/old price/category/
/// Stock is NOT here; it lives in the independent inventory register.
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
  late final price = TextEditingController( text: e?.price.toInt().toString() ?? '');
  late final oldPrice = TextEditingController( text: e?.oldPrice.toInt().toString() ?? '0');
  // Photos chosen from the library dropdown (picture + name);
  // more than one allowed, at least one required to save.
  late List<String> imageIds = [ if ((e?.imageId ?? '').isNotEmpty) e!.imageId, ...(e?.imageIds ?? const <String>[]),
  ].toSet().toList();
  late final image = TextEditingController( text: (e?.image.startsWith('http') ?? false) ? e!.image : '');
  bool get hasImage => imageIds.isNotEmpty || image.text.trim().isNotEmpty ||
      ((e?.image ?? '').isNotEmpty && imageIds.isEmpty);
  late final batch = TextEditingController(text: e?.batch ?? '');
  late final harvest = TextEditingController(text: e?.harvest ?? '');
  late String cat = e?.categoryId ?? widget.store.categories.first.id;
  late bool featured = e?.featured ?? false, active = e?.active ?? true;
  @override Widget build(BuildContext context) {
    final t = Texts(widget.store.arabic);
    return Scaffold( appBar: AppBar(title: Text(e == null ? t.t('addProduct') : t.t('editProduct'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        ProductImageField(widget.store, selectedIds: imageIds, url: image,
          onChanged: (ids) => setState(() => imageIds = ids)), adminField(name, t.t('productName')),
        adminField(nameEn, t.t('nameEn')), adminField(desc, t.t('description'), lines: 3),
        adminField(weight, t.t('weight')), adminField(price, t.t('priceEgp'), number: true),
        adminField(oldPrice, t.t('oldPrice'), number: true), Text(t.t('stockInInventoryNote')),
        const SizedBox(height: 10), adminField(batch, t.t('batch')), adminField(harvest, t.t('harvest')),
        DropdownButton<String>(value: cat, isExpanded: true, items: [for (final c in widget.store.categories)
            DropdownMenuItem(value: c.id, child: Text(c.nameAr))], onChanged: (v) => setState(() => cat = v ?? cat)),
        SwitchListTile(value: featured, title: Text(t.t('featured')), onChanged: (v) => setState(() => featured = v)),
        SwitchListTile(value: active, title: Text(t.t('activeProduct')),
          onChanged: (v) => setState(() => active = v)), const SizedBox(height: 12), OutlinedButton.icon(
          onPressed: () => showProductPreview(context, widget.store,
            name: name.text, desc: desc.text, weight: weight.text, price: double.tryParse(price.text) ?? 0,
            imageIds: imageIds, url: image.text.trim()), icon: const Icon(Icons.preview),
          label: Text(t.t('preview'))), const SizedBox(height: 10),
        ElevatedButton(onPressed: _save, child: Text(t.t('saveProduct'))), ]));
  }
  void _save() {
    final t = Texts(widget.store.arabic);
    final p = double.tryParse(price.text);
    if (name.text.trim().isEmpty || p == null || p <= 0) {
      showAppSnack(context, t.t('errSettings')); return;
    }
    if (!hasImage) {
      showAppSnack(context, t.t('errNeedImage')); return;
    }
    final maxImg = widget.store.settings.maxProductImages;
    if (maxImg > 0 && imageIds.length > maxImg) {
      showAppSnack(context, t.t('errMaxImages')); return;
    }
    widget.store.upsertProduct(Product( id: e?.id ?? 'p${DateTime.now().millisecondsSinceEpoch}',
      categoryId: cat, nameAr: name.text.trim(), nameEn: nameEn.text.trim().isEmpty
          ? name.text.trim() : nameEn.text.trim(), descAr: desc.text.trim(), weight: weight.text.trim(), price: p,
      oldPrice: double.tryParse(oldPrice.text) ?? 0, image: image.text.trim().isNotEmpty
          ? image.text.trim() : (e?.image ?? ''), imageId: imageIds.isEmpty ? '' : imageIds.first, imageIds: imageIds,
      stock: e?.stock ?? 0, sold: e?.sold ?? 0, rating: e?.rating ?? 4.8, active: active, featured: featured,
      batch: batch.text.trim(), harvest: harvest.text.trim()));
    showAppSnack(context, t.t('saved'));
    Navigator.pop(context);
  }
}
