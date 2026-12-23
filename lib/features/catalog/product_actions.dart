import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../core/texts/message_templates.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/product.dart';
import '../../data/services/whatsapp_service.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_features.dart';
import '../../widgets/app_snack.dart';
import '../../data/store/store_cart.dart';
class ProductActions extends StatefulWidget {
  final AppStore store;
  final Product p;
  const ProductActions(this.store, this.p, {super.key});
  @override State<ProductActions> createState() => _State();
}
class _State extends State<ProductActions> {
  int qty = 1;
  @override
  Widget build(BuildContext context) {
    final store = widget.store, p = widget.p;
    final t = Texts(store.arabic);
    return Column(children: [
      if (p.stock > 0) Row(mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('${t.t('quantity')}:',
            style: const TextStyle(fontSize: 17)),
          IconButton(icon: const Icon(Icons.remove_circle_outline),
            onPressed: qty > 1 ? () => setState(() => qty--) : null),
          Text('$qty', style: const TextStyle(
            fontSize: 19, fontWeight: FontWeight.bold)),
          IconButton(icon: const Icon(Icons.add_circle,
              color: AppColors.gold),
            onPressed: qty < p.stock
                ? () => setState(() => qty++) : null),
        ]),
      SizedBox(width: double.infinity, height: 56,
        child: ElevatedButton.icon(
        onPressed: p.stock <= 0 ? null : () {
          store.addToCart(p.id, qty);
          showAppSnack(context, t.t('added'));
        },
        icon: const Icon(Icons.shopping_cart),
        label: Text(t.t('addToCart'),
          style: const TextStyle(fontSize: 18)))),
      const SizedBox(height: 10),
      SizedBox(width: double.infinity, height: 56,
        child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.whatsapp),
        onPressed: () => WhatsappService.order(
          Msg.product(p.nameAr, p.weight, p.price.toInt()),
          number: store.settings.whatsapp),
        icon: const Icon(Icons.chat, size: 26),
        label: Text(t.t('waOrderBig'),
          style: const TextStyle(fontSize: 18)))),
      TextButton(
        style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
        onPressed: () => WhatsappService.order(
          Msg.ask(p.nameAr), number: store.settings.whatsapp),
        child: Text(t.t('askWhatsapp'),
          style: const TextStyle(fontSize: 16))),
      if (p.stock <= 0)
        OutlinedButton.icon(
          onPressed: () {
            store.toggleNotify(p.id);
            showAppSnack(context, t.t('notifyOn'));
          },
          icon: const Icon(Icons.notifications_active),
          label: Text(t.t('notifyMe'))),
      OutlinedButton.icon(
        onPressed: () {
          store.subscribe(p.id);
          showAppSnack(context, t.t('subCreated'));
        },
        icon: const Icon(Icons.calendar_month),
        label: Text(t.t('subscribe'))),
      Text(t.t('subHint'), textAlign: TextAlign.center,
        style: const TextStyle(color: AppColors.muted, fontSize: 13)),
    ]);
  }
}
