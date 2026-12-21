import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../core/texts/message_templates.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/product.dart';
import '../../data/services/whatsapp_service.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_features.dart';
import '../../widgets/app_snack.dart';
class ProductActions extends StatelessWidget {
  final AppStore store;
  final Product p;
  const ProductActions(this.store, this.p, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    return Column(children: [
      ElevatedButton.icon(
        onPressed: p.stock <= 0 ? null : () {
          store.addToCart(p.id);
          showAppSnack(context, t.t('added'));
        },
        icon: const Icon(Icons.shopping_cart),
        label: Text(t.t('addToCart'))),
      const SizedBox(height: 10),
      ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.whatsapp),
        onPressed: () => WhatsappService.order(
          Msg.product(p.nameAr, p.weight, p.price.toInt())),
        icon: const Icon(Icons.chat),
        label: Text(t.t('whatsappOrder'))),
      TextButton(onPressed: () => WhatsappService.ask(p.nameAr),
        child: Text(t.t('askWhatsapp'))),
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
