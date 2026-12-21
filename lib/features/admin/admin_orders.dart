import 'package:flutter/material.dart';
import '../../core/config/app_config.dart';
import '../../core/texts/app_texts.dart';
import '../../core/texts/message_templates.dart';
import '../../data/services/platform_service.dart';
import '../../data/services/whatsapp_service.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_orders.dart';
import '../account/orders_screen.dart';
class AdminOrders extends StatelessWidget {
  final AppStore store;
  const AdminOrders(this.store, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    if (store.orders.isEmpty) {
      return Center(child: Text(t.t('noOrders'),
        style: const TextStyle(fontSize: 17)));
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
              Wrap(spacing: 6, children: [
                for (final (label, msg) in [
                  (t.t('tplConfirm'), Msg.tplConfirm(o.name)),
                  (t.t('tplShipped'), Msg.tplShipped(o.name)),
                  (t.t('tplThanks'), Msg.tplThanks(o.name)),
                ])
                  ActionChip(label: Text(label),
                    onPressed: () =>
                      WhatsappService.toCustomer(o.phone, msg)),
                ActionChip(label: Text(t.t('shareInvoice')),
                  onPressed: () => WhatsappService.toCustomer(o.phone,
                    Msg.invoice(o.id.substring(o.id.length - 6),
                      o.items.map((e) => '${e.name} × ${e.qty}')
                        .join('\n'), o.total.toInt()))),
              ]),
            ])));
      });
  }
}
