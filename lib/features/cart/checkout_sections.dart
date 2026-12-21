import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../core/texts/message_templates.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/saved_address.dart';
import '../../data/services/whatsapp_service.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_settings.dart';
export 'checkout_totals.dart';
/// Saved addresses + clear delivery/pickup choices with fee beside
/// each + shipping-range note + WhatsApp fee button (UI only).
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
            DropdownMenuItem(value: a,
              child: Text('${a.label} • ${a.governorate}',
                overflow: TextOverflow.ellipsis))],
          onChanged: (a) { if (a != null) onPickAddress(a); }),
        const SizedBox(height: 12)],
      Text(t.t('choosePlace'), style: const TextStyle(
        fontSize: 18, fontWeight: FontWeight.bold)),
      for (final z in store.activeZones)
        Card(child: RadioListTile<String>(
          value: z.id, groupValue: store.selectedZone?.id,
          onChanged: (v) { if (v != null) store.selectZone(v); },
          title: Text(z.name, style: const TextStyle(fontSize: 16)),
          subtitle: Text([
            z.isPickup ? t.t('pickup') : t.t('homeDelivery'),
            if (z.isPickup && z.pickupPlace.isNotEmpty) z.pickupPlace,
            if (z.note.isNotEmpty) z.note].join(' • ')),
          secondary: Text(store.feeLabel(z),
            style: const TextStyle(fontWeight: FontWeight.bold,
              color: AppColors.oliveDark)))),
      const SizedBox(height: 8),
      Card(color: AppColors.beige, child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.t('feeRangeNote'),
              style: const TextStyle(fontSize: 15, height: 1.5)),
            if (store.settings.outsideEgyptText.isNotEmpty)
              Padding(padding: const EdgeInsets.only(top: 6),
                child: Text(store.settings.outsideEgyptText,
                  style: const TextStyle(fontSize: 15, height: 1.5))),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.whatsapp,
                  minimumSize: const Size(0, 48)),
                onPressed: () => WhatsappService.order(
                  Msg.shippingAsk(store.selectedZone?.name ?? ''),
                  number: store.settings.whatsapp),
                icon: const Icon(Icons.chat),
                label: Text(t.t('askFeeWa'))),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 48)),
                onPressed: () => WhatsappService.order(
                  Msg.outsideEgypt(), number: store.settings.whatsapp),
                icon: const Icon(Icons.public),
                label: Text(t.t('outsideEgypt'))),
            ]),
          ]))),
      const SizedBox(height: 12),
    ]);
  }
}
