import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../core/texts/message_templates.dart';
import '../../data/services/platform_service.dart';
import '../../data/services/whatsapp_service.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_orders.dart';
import '../../data/store/store_sync.dart';
import 'admin_orders_header.dart';
import '../account/orders_screen.dart';
class AdminOrders extends StatelessWidget {
  final AppStore store;
  const AdminOrders(this.store, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    return ListView(padding: const EdgeInsets.all(12), children: [
      AdminOrdersHeader(store),
      if (store.orders.isEmpty)
        Padding(padding: const EdgeInsets.all(24),
          child: Center(child: Text(t.t('noOrders'),
            style: const TextStyle(fontSize: 17)))),
      for (final o in store.orders) _card(context, t, o),
    ]);
  }
  Widget _card(BuildContext context, Texts t, dynamic o) {
        return Card(child: Padding(padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${o.name} • ${o.phone}', style: const TextStyle(
                fontSize: 17, fontWeight: FontWeight.bold)),
              Text(o.address),
              if (o.notes.isNotEmpty) Text(o.notes),
              for (final it in o.items) Text('${it.name} × ${it.qty}'),
              Text('${t.t('total')}: ${o.total.toInt()} '
                '${store.currency} • ${o.payment == 'cash' ? t.t('cash') : t.t('transfer')}',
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
              Text('${t.t('deliveryFee')}: '
                '${o.feeIsRange ? '${o.feeMin.toInt()}-${o.feeMax.toInt()}' : o.shippingFee.toInt()} '
                '${store.currency}'
                '${o.actualShippingFee >= 0 ? ' • ${t.t('actualFee')}: ${o.actualShippingFee.toInt()}' : ''}'),
              Wrap(spacing: 6, children: [
                ActionChip(label: Text(t.t('saveActualFee')),
                  onPressed: () => _actualFee(context, t, o)),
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
  }
  void _actualFee(BuildContext context, Texts t, dynamic o) {
    final c = TextEditingController(
      text: o.actualShippingFee >= 0
          ? o.actualShippingFee.toInt().toString() : '');
    showDialog(context: context, builder: (_) => AlertDialog(
      title: Text(t.t('actualFee')),
      content: TextField(controller: c,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(hintText: t.t('actualFee'))),
      actions: [TextButton(onPressed: () {
        final v = double.tryParse(c.text);
        if (v != null && v >= 0) store.setActualShippingFee(o, v);
        Navigator.pop(context);
      }, child: Text(t.t('save')))]));
  }
}
