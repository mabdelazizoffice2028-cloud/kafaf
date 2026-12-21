import 'package:flutter/material.dart';
import '../../core/config/app_config.dart';
import '../../data/store/app_store.dart';
class AdminReport extends StatelessWidget {
  final AppStore store;
  const AdminReport(this.store, {super.key});
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = store.orders.where((o) =>
      o.createdAt.day == now.day && o.createdAt.month == now.month).toList();
    final month = store.orders.where((o) =>
      o.createdAt.month == now.month && o.createdAt.year == now.year).toList();
    double sum(List l) => l.fold(0.0, (a, o) => a + o.total);
    final counts = <String, int>{};
    for (final o in store.orders) {
      for (final i in o.items) counts[i.name] = (counts[i.name] ?? 0) + i.qty;
    }
    final best = counts.entries.isEmpty ? '-'
        : (counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value)))
            .first.key;
    return ListView(padding: const EdgeInsets.all(16), children: [
      _card('طلبات النهارده', '${today.length}'),
      _card('مبيعات النهارده', '${sum(today).toInt()} ${AppConfig.currencyAr}'),
      _card('طلبات الشهر', '${month.length}'),
      _card('مبيعات الشهر', '${sum(month).toInt()} ${AppConfig.currencyAr}'),
      _card('أكتر منتج اتباع', best),
      _card('منتجات قربت تخلص',
        '${store.products.where((p) => p.stock <= 5).length}'),
    ]);
  }
  Widget _card(String title, String value) => Card(child: ListTile(
    title: Text(title, style: const TextStyle(fontSize: 16)),
    trailing: Text(value, style: const TextStyle(
      fontSize: 19, fontWeight: FontWeight.bold))));
}
