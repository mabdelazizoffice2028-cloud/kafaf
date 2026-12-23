import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_settings.dart';
import '../../data/store/store_sync.dart';
import '../../widgets/app_snack.dart';
/// Admin orders header: unread count, check/merge, sync queue.
class AdminOrdersHeader extends StatelessWidget {
  final AppStore store;
  const AdminOrdersHeader(this.store, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    return Card(
        child: Padding(padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${t.t('unreadOrders')}: ${store.unreadAdminOrders}',
                style: const TextStyle(fontSize: 14.5,
                  fontWeight: FontWeight.bold)),
              if (store.pendingSyncOrders > 0)
                Text('${t.t('syncPending')}: '
                  '${store.pendingSyncOrders} • ${t.t('syncLater')}'),
              Wrap(spacing: 8, children: [
                ElevatedButton.icon(
                  onPressed: () async {
                    final n = await store.pollSupabaseOrders();
                    if (context.mounted) {
                      showAppSnack(context, n > 0
                          ? '${t.t('newOrders')}: $n'
                          : t.t('noNewOrders'));
                    }
                  },
                  icon: const Icon(Icons.refresh),
                  label: Text(t.t('checkOrders'))),
                OutlinedButton.icon(
                  onPressed: store.markOrdersRead,
                  icon: const Icon(Icons.done_all),
                  label: Text(t.t('markAllRead'))),
                OutlinedButton.icon(
                  onPressed: () async {
                    await store.flushSync();
                    if (context.mounted) {
                      showAppSnack(context, t.t('syncDone'));
                    }
                  },
                  icon: const Icon(Icons.sync),
                  label: Text(t.t('syncNow'))),
              ]),
            ])));
  }
}
