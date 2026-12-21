import 'package:flutter/material.dart';
import '../../core/config/app_config.dart';
import '../../core/texts/app_texts.dart';
import '../../core/theme/app_colors.dart';
import '../../data/store/app_store.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/product_image.dart';
import 'checkout_screen.dart';
class CartScreen extends StatefulWidget {
  final AppStore store;
  const CartScreen(this.store, {super.key});
  @override State<CartScreen> createState() => _State();
}
class _State extends State<CartScreen> {
  final coupon = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final store = widget.store, t = Texts(store.arabic);
    if (store.cart.isEmpty) return EmptyState(t.t('emptyCart'));
    return ListView(padding: const EdgeInsets.all(16), children: [
      for (final e in store.cart.entries)
        if (store.byId(e.key) != null) _row(store, e.key, e.value),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: TextField(controller: coupon,
          decoration: InputDecoration(hintText: t.t('coupon')))),
        const SizedBox(width: 8),
        ElevatedButton(
          style: ElevatedButton.styleFrom(minimumSize: const Size(90, 52)),
          onPressed: () {
            final ok = store.applyCoupon(coupon.text);
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(ok ? t.t('couponOk') : t.t('couponBad'))));
            setState(() {});
          }, child: Text(t.t('apply'))),
      ]),
      const SizedBox(height: 16),
      if (store.freeShipLeft > 0) ...[
        LinearProgressIndicator(
          value: (1 - store.freeShipLeft / 200).clamp(0, 1).toDouble(),
          color: AppColors.olive, backgroundColor: AppColors.beige),
        Text('${t.t('freeShip')} • ${store.freeShipLeft.toInt()}',
          style: const TextStyle(color: AppColors.muted)),
        const SizedBox(height: 12),
      ],
      _line(t.t('subtotal'), store.subtotal),
      if (store.discount > 0) _line(t.t('discount'), -store.discount),
      _line(t.t('shipping'), store.shipping, free: store.shipping == 0, t: t),
      const Divider(),
      _line(t.t('total'), store.total, bold: true),
      const SizedBox(height: 16),
      ElevatedButton(onPressed: () => Navigator.push(context,
        MaterialPageRoute(builder: (_) => CheckoutScreen(store))),
        child: Text(t.t('checkout'))),
      const SizedBox(height: 70),
    ]);
  }
  Widget _row(AppStore store, String id, int qty) {
    final p = store.byId(id)!;
    return Card(child: ListTile(
      leading: SizedBox(width: 56,
        child: ClipRRect(borderRadius: BorderRadius.circular(10),
          child: ProductImage(p.image, height: 56))),
      title: Text(p.name(store.arabic),
        style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text('${p.price.toInt()} ${AppConfig.currencyAr}'),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        IconButton(icon: const Icon(Icons.remove_circle_outline),
          onPressed: () => store.setQty(id, qty - 1)),
        Text('$qty', style: const TextStyle(fontSize: 17)),
        IconButton(icon: const Icon(Icons.add_circle, color: AppColors.gold),
          onPressed: () => store.setQty(id, qty + 1)),
        IconButton(icon: const Icon(Icons.delete, color: AppColors.danger),
          onPressed: () => store.setQty(id, 0)),
      ])));
  }
  Widget _line(String label, double value,
      {bool bold = false, bool free = false, Texts? t}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: TextStyle(fontSize: 17,
        fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
      Text(free ? t!.t('free') : '${value.toInt()} ${AppConfig.currencyAr}',
        style: TextStyle(fontSize: 17,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          color: bold ? AppColors.oliveDark : null)),
    ]));
}
