import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../core/theme/app_design.dart';
import '../../data/services/platform_service.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_admin.dart';
import 'admin_stats.dart';
import '../../widgets/app_snack.dart';
import '../../widgets/sales_chart.dart';
import 'admin_ui.dart';
import 'admin_usage.dart';

/// Month account: sales, income (delivered), orders, average.
class AdminReport extends StatelessWidget {
  final AppStore store;
  const AdminReport(this.store, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    String m(double v) => '${v.toInt()} ${store.currency}';
    final counts = <String, int>{};
    for (final o in store.orders) {
      if (o.status == 'rejected') continue;
      for (final i in o.items) counts[i.name] = (counts[i.name] ?? 0) + i.qty;
    }
    final best = counts.isEmpty ? '-'
        : (counts.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value))).first.key;
    final kpis = [
      AdminKpi(t.t('salesMonth'), m(store.monthSales), Icons.payments),
      AdminKpi(t.t('incomeMonth'), m(store.monthIncome), Icons.savings),
      AdminKpi(t.t('ordersMonth'), '${store.monthOrderCount}',
          Icons.receipt_long),
      AdminKpi(t.t('deliveredMonth'), '${store.monthDelivered}',
          Icons.local_shipping),
      AdminKpi(t.t('avgOrder'), m(store.monthAvgOrder), Icons.calculate),
      AdminKpi(t.t('salesToday'), m(store.todaySales), Icons.today),
    ];
    return ListView(padding: const EdgeInsets.all(AppDesign.adminPad),
      children: [
        AdminSection(title: t.t('monthSummary'), icon: Icons.bar_chart,
          children: [
            GridView.count(crossAxisCount: 2, shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10, crossAxisSpacing: 10,
              childAspectRatio: 1.3, children: kpis),
          ]),
        AdminUsage(store),
        AdminStats(store),
        AdminSection(title: t.t('salesChart'), icon: Icons.show_chart,
          children: [SalesChart(store.last7DaysSales)]),
        AdminSection(title: t.t('tabReports'), icon: Icons.insights,
          children: [
            _row(t.t('ordersToday'), '${store.todayOrderCount}'),
            _row(t.t('bestProduct'), best),
            _row(t.t('lowStock'),
                '${store.products.where((p) => p.stock <= 5).length}'),
            const SizedBox(height: 10),
            OutlinedButton.icon(onPressed: () async {
              await PlatformService.copy(store.exportOrdersCsv());
              if (context.mounted) showAppSnack(context, t.t('exportDone'));
            }, icon: const Icon(Icons.download, size: 18),
              label: Text(t.t('exportOrders'))),
          ]),
      ]);
  }
  Widget _row(String a, String b) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(children: [
      Expanded(child: Text(a,
        style: const TextStyle(fontSize: AppDesign.adminFont))),
      Text(b, style: const TextStyle(fontSize: AppDesign.adminFont,
        fontWeight: FontWeight.w700)),
    ]));
}
