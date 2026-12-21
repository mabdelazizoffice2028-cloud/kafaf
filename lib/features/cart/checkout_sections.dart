import 'package:flutter/material.dart';
import '../../core/config/app_config.dart';
import '../../core/texts/app_texts.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/saved_address.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_features.dart';
/// Saved-address + governorate + totals section (UI only).
class CheckoutSections extends StatelessWidget {
  final AppStore store;
  final void Function(SavedAddress) onPickAddress;
  const CheckoutSections(this.store, this.onPickAddress, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (store.addresses.isNotEmpty) ...[
        DropdownButtonFormField<SavedAddress>(
          decoration: InputDecoration(labelText: t.t('savedAddresses')),
          items: [for (final a in store.addresses)
            DropdownMenuItem(value: a, child: Text(
              '${a.label} • ${a.governorate}',
              overflow: TextOverflow.ellipsis))],
          onChanged: (a) { if (a != null) onPickAddress(a); }),
        const SizedBox(height: 12),
      ],
      DropdownButtonFormField<String>(
        value: store.deliveryFees.containsKey(store.governorate)
            ? store.governorate : store.deliveryFees.keys.first,
        decoration: InputDecoration(labelText: t.t('governorate')),
        items: [for (final e in store.deliveryFees.entries)
          DropdownMenuItem(value: e.key, child: Text(
            '${e.key} • ${e.value.toInt()} ${AppConfig.currencyAr}'))],
        onChanged: (v) { if (v != null) store.setGovernorate(v); }),
      const SizedBox(height: 12),
    ]);
  }
}
class CheckoutTotals extends StatelessWidget {
  final AppStore store;
  const CheckoutTotals(this.store, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (store.loyaltyPoints >= 100)
        SwitchListTile(value: store.usePoints,
          onChanged: store.setUsePoints,
          title: Text('${t.t('usePoints')} '
            '(${store.loyaltyPoints} ${t.t('points')})'),
          subtitle: Text(t.t('pointsHint'))),
      Text('${t.t('deliveryFee')}: '
        '${store.shipping == 0 ? t.t('free') : store.shipping.toInt()}',
        style: const TextStyle(fontSize: 16)),
      Text('${t.t('total')}: ${store.total.toInt()} ${AppConfig.currencyAr}',
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Row(children: [
        const Icon(Icons.verified, color: AppColors.olive, size: 20),
        const SizedBox(width: 6),
        Expanded(child: Text(t.t('guaranteeText'),
          style: const TextStyle(fontSize: 13, color: AppColors.muted))),
      ]),
    ]);
  }
}
