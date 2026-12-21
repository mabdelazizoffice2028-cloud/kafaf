import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../data/models/delivery_zone.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_settings.dart';
import '../../widgets/app_snack.dart';
import 'admin_field.dart';
/// Zones/pickup CRUD: fee by place, paid on delivery.
class AdminZones extends StatefulWidget {
  final AppStore store;
  const AdminZones(this.store, {super.key});
  @override State<AdminZones> createState() => _State();
}
class _State extends State<AdminZones> {
  final name = TextEditingController(), fee = TextEditingController();
  final feeMin = TextEditingController(), feeMax = TextEditingController();
  final place = TextEditingController(), note = TextEditingController();
  bool pickup = false;
  String? editingId;
  @override
  Widget build(BuildContext context) {
    final store = widget.store, t = Texts(store.arabic);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      adminTitle(t.t('zonesTitle')),
      Text(t.t('zonesHint')),
      const SizedBox(height: 10),
      for (final z in store.zones)
        Card(child: ListTile(
          leading: Icon(z.isPickup ? Icons.store : Icons.local_shipping),
          title: Text('${z.name} • ${store.feeLabel(z)}'),
          subtitle: Text(z.isPickup
              ? '${t.t('pickup')}: ${z.pickupPlace}' : t.t('homeDelivery')),
          trailing: Wrap(children: [
            Switch(value: z.active, onChanged: (v) {
              z.active = v; store.upsertZone(z);
            }),
            IconButton(icon: const Icon(Icons.edit),
              onPressed: () => setState(() {
                editingId = z.id; name.text = z.name;
                fee.text = z.fee.toInt().toString();
                feeMin.text = z.feeMin.toInt().toString();
                feeMax.text = z.feeMax.toInt().toString();
                place.text = z.pickupPlace; note.text = z.note;
                pickup = z.isPickup;
              })),
            IconButton(icon: const Icon(Icons.delete),
              onPressed: () => store.deleteZone(z.id)),
          ]))),
      const SizedBox(height: 12),
      adminField(name, t.t('zoneName')),
      adminField(fee, t.t('feeEstimate'), number: true),
      Text(t.t('zoneRangeHint')),
      Row(children: [
        Expanded(child: adminField(feeMin, t.t('feeMin'), number: true)),
        const SizedBox(width: 8),
        Expanded(child: adminField(feeMax, t.t('feeMax'), number: true)),
      ]),
      SwitchListTile(value: pickup, title: Text(t.t('isPickup')),
        onChanged: (v) => setState(() => pickup = v)),
      if (pickup) adminField(place, t.t('pickupPlace')),
      adminField(note, t.t('zoneNote')),
      ElevatedButton(onPressed: _save, child: Text(t.t('addZone'))),
    ]);
  }
  void _save() {
    final t = Texts(widget.store.arabic);
    final ok = widget.store.upsertZone(DeliveryZone(
      id: editingId ??
          'z${DateTime.now().millisecondsSinceEpoch}',
      name: name.text.trim(),
      fee: double.tryParse(fee.text) ?? -1,
      feeMin: double.tryParse(feeMin.text),
      feeMax: double.tryParse(feeMax.text),
      isPickup: pickup, pickupPlace: place.text.trim(),
      note: note.text.trim()));
    if (!ok) { showAppSnack(context, t.t('errZone')); return; }
    setState(() {
      editingId = null; pickup = false;
      name.clear(); fee.clear(); feeMin.clear(); feeMax.clear();
      place.clear(); note.clear();
    });
    showAppSnack(context, t.t('saved'));
  }
}
