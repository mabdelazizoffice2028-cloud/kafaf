import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../data/services/platform_service.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_stats.dart';
import '../../data/store/store_images.dart';
import '../../data/store/store_inventory_extra.dart';
import '../../widgets/app_snack.dart';
import 'admin_ui.dart';

/// Light stats, pending-review approval, settings/products backup.
class AdminStats extends StatelessWidget {
  final AppStore store;
  const AdminStats(this.store, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    String m(double v) => '${v.toInt()} ${store.currency}';
    return Column(children: [
        AdminSection(title: t.t('weeklyVisits'), icon: Icons.visibility,
          children: [
            _row(t.t('weeklyVisits'), '${store.thisWeekVisits}'),
            _row(t.t('weekSales'), m(store.weekSales)),
            for (final e in store.topOf(store.productViews))
              _row('${t.t('topViewed')}: ${store.productName(e.key)}',
                  '${e.value} ${t.t('views')}'),
            for (final e in store.topOf(store.productOrders))
              _row('${t.t('topOrdered')}: ${store.productName(e.key)}',
                  '${e.value} ${t.t('ordersWord')}'),
            Text(t.t('statsNote'), style: const TextStyle(fontSize: 12)),
            Text(t.t('catalogCached'), style: const TextStyle(fontSize: 12)),
          ]),
        if (store.reviews.any((r) => !r.approved))
          AdminSection(title: t.t('pendingReviews'), icon: Icons.rate_review,
            children: [
              for (var i = 0; i < store.reviews.length; i++)
                if (!store.reviews[i].approved)
                  ListTile(dense: true,
                    title: Text('${store.reviews[i].name} '
                        '(${store.productName(store.reviews[i].productId)})'),
                    subtitle: Text(store.reviews[i].comment),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton(icon: const Icon(Icons.check_circle),
                        tooltip: t.t('approve'),
                        onPressed: () => store.approveReview(i)),
                      IconButton(icon: const Icon(Icons.delete),
                        onPressed: () => store.deleteReview(i)),
                    ])),
            ]),
        AdminSection(title: t.t('largestImages'), icon: Icons.photo_library,
          children: [
            for (final img in store.searchLibrary('', '', sort: 'size').take(5))
              _row(img.name, '${(img.sizeBytes / 1024).round()} KB'),
            for (final r in (store.inventory.toList()
                  ..sort((a, b) => a.remaining.compareTo(b.remaining))).take(5))
              _row('${t.t('lowestRemaining')}: ${store.productName(r.productId)}',
                  '${r.remaining.toInt()} ${r.unit}'),
            for (final r in store.lowStockItems)
              _row('${t.t('lowStockAlert')}: ${store.productName(r.productId)}',
                  '${r.remaining.toInt()} ${r.unit}'),
          ]),
        AdminSection(title: t.t('backupSettings'), icon: Icons.backup,
          children: [
            OutlinedButton.icon(onPressed: () async {
              await PlatformService.copy(store.settingsBackupJson());
              if (context.mounted) showAppSnack(context, t.t('backupDone'));
            }, icon: const Icon(Icons.copy, size: 18),
              label: Text(t.t('backupSettings'))),
            OutlinedButton.icon(onPressed: () => _restore(context),
              icon: const Icon(Icons.restore, size: 18),
              label: Text(t.t('restoreSettings'))),
          ]),
    ]);
  }
  void _restore(BuildContext context) {
    final ctl = TextEditingController();
    final t = Texts(store.arabic);
    showDialog(context: context, builder: (c) => AlertDialog(
      title: Text(t.t('restoreSettings')),
      content: TextField(controller: ctl, maxLines: 5,
        decoration: InputDecoration(hintText: t.t('restoreHint'))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c),
          child: Text(t.t('cancel'))),
        ElevatedButton(onPressed: () {
          final ok = store.restoreSettingsBackup(ctl.text.trim());
          Navigator.pop(c);
          showAppSnack(context, t.t(ok ? 'restoreDone' : 'restoreBad'));
        }, child: Text(t.t('restoreSettings'))),
      ]));
  }
  Widget _row(String a, String b) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(children: [
      Expanded(child: Text(a)),
      Text(b, style: const TextStyle(fontWeight: FontWeight.w700)),
    ]));
}
