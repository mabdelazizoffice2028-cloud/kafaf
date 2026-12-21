import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../data/models/product.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_orders.dart';
class ProductForm extends StatefulWidget {
  final AppStore store;
  final Product? existing;
  const ProductForm(this.store, {super.key, this.existing});
  @override State<ProductForm> createState() => _State();
}
class _State extends State<ProductForm> {
  late final name = TextEditingController(text: widget.existing?.nameAr ?? '');
  late final desc = TextEditingController(text: widget.existing?.descAr ?? '');
  late final weight = TextEditingController(text: widget.existing?.weight ?? '');
  late final price = TextEditingController(
    text: widget.existing?.price.toInt().toString() ?? '');
  late final stock = TextEditingController(
    text: widget.existing?.stock.toString() ?? '20');
  late final image = TextEditingController(text: widget.existing?.image ?? '');
  late String cat = widget.existing?.categoryId ?? 'white_honey';
  @override
  Widget build(BuildContext context) {
    final t = Texts(widget.store.arabic);
    return Scaffold(
    appBar: AppBar(title: Text(widget.existing == null
      ? t.t('addProduct') : t.t('editProduct'))),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      _f(name, t.t('productName')), _f(desc, t.t('description')), _f(weight, t.t('weight')),
      _f(price, t.t('priceEgp'), number: true),
      _f(stock, t.t('stock'), number: true),
      _f(image, t.t('imageUrl')),
      DropdownButton<String>(value: cat, isExpanded: true,
        items: [for (final c in widget.store.categories)
          DropdownMenuItem(value: c.id, child: Text(c.nameAr))],
        onChanged: (v) => setState(() => cat = v ?? cat)),
      const SizedBox(height: 16),
      ElevatedButton(onPressed: _save, child: Text(t.t('saveProduct'))),
    ]));
  }
  Widget _f(TextEditingController c, String hint, {bool number = false}) =>
    Padding(padding: const EdgeInsets.only(bottom: 12),
      child: TextField(controller: c,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(hintText: hint)));
  void _save() {
    if (name.text.trim().isEmpty) return;
    final old = widget.existing;
    widget.store.upsertProduct(Product(
      id: old?.id ?? 'p${DateTime.now().millisecondsSinceEpoch}',
      categoryId: cat, nameAr: name.text.trim(),
      nameEn: old?.nameEn ?? name.text.trim(),
      descAr: desc.text.trim(), weight: weight.text.trim(),
      price: double.tryParse(price.text) ?? 0,
      oldPrice: old?.oldPrice ?? 0,
      image: image.text.trim().isEmpty
          ? 'assets/images/products_honey.jpg' : image.text.trim(),
      stock: int.tryParse(stock.text) ?? 0,
      sold: old?.sold ?? 0, rating: old?.rating ?? 4.8,
      active: old?.active ?? true, featured: old?.featured ?? false));
    Navigator.pop(context);
  }
}
