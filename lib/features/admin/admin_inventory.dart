import 'package:flutter/material.dart'; import '../../core/texts/app_texts.dart';
import '../../data/models/product.dart'; import '../../data/store/app_store.dart';
import '../../data/store/store_inventory.dart'; import '../../data/store/store_inventory_extra.dart';
import '../../widgets/app_snack.dart'; import '../../widgets/empty_state.dart';
import 'admin_field.dart';

/// Independent inventory register: brought / remaining / pack / unit
/// per product, with automatic movement log. Not in product form.
class AdminInventory extends StatelessWidget {
  final AppStore store;
  const AdminInventory(this.store, {super.key});
  String _n(double v) =>
      v == v.roundToDouble() ? '${v.toInt()}' : v.toStringAsFixed(1);
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    store.ensureInventory();
    if (store.products.isEmpty) return EmptyState(t.t('tabInventory'));
    return ListView(padding: const EdgeInsets.all(14), children: [
      for (final p in store.products) _tile(context, t, p),
      const SizedBox(height: 16),
      Text(t.t('inventoryLog'),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      for (final m in store.inventoryLog.take(30))
        ListTile(dense: true,
          title: Text(store.byId(m.productId)?.name(store.arabic) ??
              m.productId),
          subtitle: Text('${m.at.split('T').first} • '
              '${t.t(m.kind == 'in' ? 'moveIn' : m.kind == 'count' ? 'moveCount' : m.kind == 'out' ? 'moveOut' : m.kind == 'return' ? 'moveReturn' : 'moveSale')} '
              '${_n(m.qty)}${m.note.isEmpty ? '' : ' • ${m.note}'}'),
          trailing: Text('${t.t('remainingNow')}: ${_n(m.remainingAfter)}')),
    ]);
  }
  Widget _tile(BuildContext context, Texts t, Product p) {
    final r = store.inventoryOf(p.id);
    final unit = (r?.unit.isNotEmpty ?? false) ? ' ${r!.unit}' : '';
    return Card(child: ListTile(
      title: Text(p.name(store.arabic)),
      subtitle: Text('${t.t('remainingNow')}: ${_n(r?.remaining ?? 0)}$unit'
          ' • ${t.t('broughtTotal')}: ${_n(r?.broughtTotal ?? 0)}$unit'
          '${(r?.unitsPerPack ?? 0) > 0 ? ' • ${_n(r!.unitsPerPack)}$unit/${r.packName.isEmpty ? t.t('packName') : r.packName} • ${t.t('packsNow')}: ${_n(r.packs)}' : ''}'),
      trailing: const Icon(Icons.edit_note),
      onTap: () => _edit(context, t, p),
    ));
  }
  void _edit(BuildContext context, Texts t, Product p) {
    final r = store.inventoryOf(p.id);
    final brought = TextEditingController();
    final remaining = TextEditingController(
        text: r == null ? '' : _n(r.remaining));
    final perPack = TextEditingController(
        text: (r?.unitsPerPack ?? 0) > 0 ? _n(r!.unitsPerPack) : '');
    final unit = TextEditingController(text: r?.unit ?? '');
    final pack = TextEditingController(text: r?.packName ?? '');
    final reason = TextEditingController();
    showDialog(context: context, builder: (c) => AlertDialog(
      title: Text('${t.t('tabInventory')}: ${p.name(store.arabic)}'),
      content: SingleChildScrollView(child: Column(
        mainAxisSize: MainAxisSize.min, children: [
          adminField(brought, t.t('brought'), number: true),
          adminField(remaining, t.t('remainingWithMe'), number: true),
          adminField(perPack, t.t('unitsPerPack'), number: true),
          adminField(unit, t.t('unit')),
          adminField(pack, t.t('packName')),
          adminField(reason, t.t('reason')),
        ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c),
            child: Text(t.t('cancel'))),
        TextButton(onPressed: () {
          final ok = store.setRemaining(p.id,
              double.tryParse(remaining.text) ?? -1,
              unit: unit.text,
              unitsPerPack: double.tryParse(perPack.text) ?? 0,
              packName: pack.text, reason: reason.text.trim());
          Navigator.pop(c);
          if (ok) showAppSnack(context, t.t('saved'));
        }, child: Text(t.t('countBtn'))),
        ElevatedButton(onPressed: () {
          final ok = store.stockIn(p.id,
              double.tryParse(brought.text) ?? 0,
              unit: unit.text,
              unitsPerPack: double.tryParse(perPack.text) ?? 0,
              packName: pack.text, reason: reason.text.trim());
          Navigator.pop(c);
          if (ok) showAppSnack(context, t.t('saved'));
        }, child: Text(t.t('stockInBtn'))),
        TextButton(onPressed: () {
          final ok = store.stockOut(p.id,
              double.tryParse(brought.text) ?? 0,
              reason: reason.text.trim());
          Navigator.pop(c);
          if (ok) showAppSnack(context, t.t('saved'));
        }, child: Text(t.t('stockOutBtn'))),
      ]));
  }
}
