import 'package:flutter/material.dart';
import '../../core/config/app_config.dart';
import '../../core/texts/app_texts.dart';
import '../../data/services/platform_service.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_admin.dart';
import '../../widgets/app_snack.dart';
import '../../widgets/sales_chart.dart';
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
    final t = Texts(store.arabic);
    return ListView(padding: const EdgeInsets.all(16), children: [
      Card(child: Padding(padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.t('salesChart'), style: const TextStyle(
              fontSize: 17, fontWeight: FontWeight.bold)),
            SalesChart(store.last7DaysSales),
          ]))),
      ElevatedButton.icon(
        onPressed: () async {
          await PlatformService.copy(store.exportOrdersCsv());
          if (context.mounted) showAppSnack(context, t.t('exportDone'));
        },
        icon: const Icon(Icons.download),
        label: Text(t.t('exportOrders'))),
      const SizedBox(height: 12),
      _card(t.t('ordersToday'), '${today.length}'),
      _card(t.t('salesToday'), '${sum(today).toInt()} ${AppConfig.currencyAr}'),
      _card(t.t('ordersMonth'), '${month.length}'),
      _card(t.t('salesMonth'), '${sum(month).toInt()} ${AppConfig.currencyAr}'),
      _card(t.t('bestProduct'), best),
      _card(t.t('lowStock'),
        '${store.products.where((p) => p.stock <= 5).length}'),
    ]);
  }
  Widget _card(String title, String value) => Card(child: ListTile(
    title: Text(title, style: const TextStyle(fontSize: 16)),
    trailing: Text(value, style: const TextStyle(
      fontSize: 19, fontWeight: FontWeight.bold))));
}
