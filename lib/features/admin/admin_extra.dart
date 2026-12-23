import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_admin.dart';
import '../../widgets/empty_state.dart';
class AdminCustomers extends StatelessWidget {
  final AppStore store;
  const AdminCustomers(this.store, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    final counts = store.customerOrderCounts;
    if (counts.isEmpty) return EmptyState(t.t('tabCustomers'));
    final entries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return ListView(padding: const EdgeInsets.all(14), children: [
      Text(t.t('repeatBuyers'),
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
      for (final e in entries)
        Card(child: ListTile(dense: true,
          leading: Icon(e.value > 1 ? Icons.stars : Icons.person),
          title: Text(e.key),
          trailing: Text('${e.value}'))),
    ]);
  }
}
class AdminCoupons extends StatefulWidget {
  final AppStore store;
  const AdminCoupons(this.store, {super.key});
  @override State<AdminCoupons> createState() => _State();
}
class _State extends State<AdminCoupons> {
  final code = TextEditingController(), percent = TextEditingController();
  final maxUses = TextEditingController(), expiry = TextEditingController();
  @override void dispose() { code.dispose(); percent.dispose();
    maxUses.dispose(); expiry.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final t = Texts(widget.store.arabic);
    return ListView(padding: const EdgeInsets.all(14), children: [
      TextField(controller: code,
        decoration: InputDecoration(hintText: t.t('couponCode'))),
      const SizedBox(height: 10),
      TextField(controller: percent, keyboardType: TextInputType.number,
        decoration: InputDecoration(hintText: t.t('couponPercent'))),
      const SizedBox(height: 10),
      TextField(controller: maxUses, keyboardType: TextInputType.number,
        decoration: InputDecoration(hintText: t.t('couponMaxUses'))),
      const SizedBox(height: 10),
      TextField(controller: expiry,
        decoration: InputDecoration(hintText: t.t('couponExpiry'))),
      const SizedBox(height: 10),
      ElevatedButton(onPressed: () {
        widget.store.upsertCoupon(code.text,
          double.tryParse(percent.text) ?? 0,
          maxUses: int.tryParse(maxUses.text) ?? 0,
          expiresAt: expiry.text);
        code.clear(); percent.clear(); maxUses.clear(); expiry.clear();
      }, child: Text(t.t('addCoupon'))),
      const SizedBox(height: 16),
      for (final e in widget.store.couponsMap.entries)
        Card(child: ListTile(dense: true,title: Text(e.key),
          subtitle: Text('${e.value.toInt()}% • ${t.t('couponUsed')} '
              '${widget.store.couponRules[e.key]?.used ?? 0}'
              '${(widget.store.couponRules[e.key]?.maxUses ?? 0) > 0 ? '/${widget.store.couponRules[e.key]!.maxUses}' : ''}'
              '${(widget.store.couponRules[e.key]?.expiresAt ?? '').isNotEmpty ? ' • ${widget.store.couponRules[e.key]!.expiresAt}' : ''}'),
          trailing: IconButton(icon: const Icon(Icons.delete),
            onPressed: () => widget.store.deleteCoupon(e.key)))),
    ]);
  }
}
