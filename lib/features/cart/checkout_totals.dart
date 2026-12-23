import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../core/theme/app_colors.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_features.dart';
/// Checkout totals only. No in-app payment: WhatsApp + COD.
class CheckoutTotals extends StatelessWidget {
  final AppStore store;
  const CheckoutTotals(this.store, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    final redeem = store.settings.loyaltyRedeemPoints;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(t.t('orderSummary'), style: const TextStyle(
        fontSize: 18, fontWeight: FontWeight.bold)),
      for (final e in store.cart.entries)
        if (store.byId(e.key) != null)
          Padding(padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(children: [
              Expanded(child: Text(
                '${store.byId(e.key)!.name(store.arabic)} '
                '(${store.byId(e.key)!.weight}) × ${e.value}')),
              Text('${(store.byId(e.key)!.price * e.value).toInt()} '
                '${store.currency}'),
            ])),
      if (store.discount > 0)
        Text('${t.t('discount')}: -${store.discount.toInt()} '
          '${store.currency}'),
      const Divider(),
      if (redeem > 0 && store.loyaltyPoints >= redeem)
        SwitchListTile(value: store.usePoints,
          onChanged: store.setUsePoints,
          title: Text('${t.t('usePoints')} '
            '(${store.loyaltyPoints} ${t.t('points')})'),
          subtitle: Text(t.t('pointsHint'))),
      Text('${t.t('deliveryFee')}: ${store.shippingLabel} '
        '• ${t.t('payOnDelivery')}',
        style: const TextStyle(fontSize: 16)),
      Text('${t.t('total')}: ${store.total.toInt()} ${store.currency}',
        style: const TextStyle(fontSize: 20,
          fontWeight: FontWeight.bold)),
      Text(t.t('finalFeeNote'),
        style: const TextStyle(color: AppColors.muted, fontSize: 14)),
      const SizedBox(height: 8),
      Row(children: [
        const Icon(Icons.verified, color: AppColors.olive, size: 20),
        const SizedBox(width: 6),
        Expanded(child: Text(t.t('guaranteeText'),
          style: const TextStyle(fontSize: 13,
            color: AppColors.muted)))]),
    ]);
  }
}
