import 'package:flutter/material.dart';
import '../../core/config/app_config.dart';
import '../../core/texts/app_texts.dart';
import '../../data/services/platform_service.dart';
import '../../data/store/app_store.dart';
import '../account/orders_screen.dart';
class AdminOrders extends StatelessWidget {
  final AppStore store;
  const AdminOrders(this.store, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    if (store.orders.isEmpty) {
      return const Center(child: Text('لا توجد طلبات بعد',
        style: TextStyle(fontSize: 17)));
    }
    return ListView.builder(padding: const EdgeInsets.all(12),
      itemCount: store.orders.length, itemBuilder: (_, i) {
        final o = store.orders[i];
        return Card(child: Padding(padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${o.name} • ${o.phone}', style: const TextStyle(
                fontSize: 17, fontWeight: FontWeight.bold)),
              Text(o.address),
              if (o.notes.isNotEmpty) Text(o.notes),
              for (final it in o.items) Text('${it.name} × ${it.qty}'),
              Text('${t.t('total')}: ${o.total.toInt()} '
                '${AppConfig.currencyAr} • ${o.payment == 'cash' ? t.t('cash') : t.t('transfer')}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
              Row(children: [
                Expanded(child: DropdownButton<String>(
                  value: o.status, isExpanded: true,
                  items: [
                    for (final s in ['pending', 'preparing', 'shipped',
                        'delivered', 'rejected'])
                      DropdownMenuItem(value: s,
                        child: Text(statusText(t, s))),
                  ],
                  onChanged: (v) { if (v != null) store.setOrderStatus(o, v); })),
                IconButton(icon: const Icon(Icons.call),
                  onPressed: () => PlatformService.openUrl('tel:${o.phone}')),
              ]),
            ])));
      });
  }
}
