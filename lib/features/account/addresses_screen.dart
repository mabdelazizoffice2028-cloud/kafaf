import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_features.dart';
import '../../widgets/empty_state.dart';
class AddressesScreen extends StatelessWidget {
  final AppStore store;
  const AddressesScreen(this.store, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    return Scaffold(appBar: AppBar(title: Text(t.t('savedAddresses'))),
      body: ListenableBuilder(listenable: store, builder: (_, __) =>
        store.addresses.isEmpty
          ? EmptyState(t.t('savedAddresses'))
          : ListView.builder(padding: const EdgeInsets.all(16),
              itemCount: store.addresses.length, itemBuilder: (_, i) {
                final a = store.addresses[i];
                return Card(child: ListTile(
                  title: Text('${a.label} • ${a.name}'),
                  subtitle: Text('${a.governorate}\n${a.address}\n${a.phone}'),
                  isThreeLine: true,
                  trailing: IconButton(icon: const Icon(Icons.delete),
                    tooltip: t.t('delete'),
                    onPressed: () => store.deleteAddress(a.id))));
              })));
  }
}
class SubscriptionsScreen extends StatelessWidget {
  final AppStore store;
  const SubscriptionsScreen(this.store, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    return Scaffold(appBar: AppBar(title: Text(t.t('subscriptions'))),
      body: ListenableBuilder(listenable: store, builder: (_, __) =>
        store.subscriptions.isEmpty
          ? EmptyState(t.t('subscriptions'))
          : ListView.builder(padding: const EdgeInsets.all(16),
              itemCount: store.subscriptions.length, itemBuilder: (_, i) {
                final s = store.subscriptions[i];
                return Card(child: ListTile(
                  title: Text(s.productName),
                  subtitle: Text('${t.t('nextDelivery')}: '
                    '${s.nextDate.day}/${s.nextDate.month}/${s.nextDate.year}'
                    '${s.active ? '' : ' • ${t.t('cancelSub')}'}'),
                  trailing: s.active ? TextButton(
                    onPressed: () => store.cancelSubscription(s.id),
                    child: Text(t.t('cancelSub'))) : null));
              })));
  }
}
