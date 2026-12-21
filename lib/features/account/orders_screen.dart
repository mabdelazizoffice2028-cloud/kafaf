import 'package:flutter/material.dart';
import '../../core/config/app_config.dart';
import '../../core/texts/app_texts.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/order.dart';
import '../../core/texts/message_templates.dart';
import '../../data/services/whatsapp_service.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_features.dart';
import '../../widgets/empty_state.dart';
String statusText(Texts t, String s) => switch (s) {
  'preparing' => t.t('stPreparing'), 'shipped' => t.t('stShipped'),
  'delivered' => t.t('stDelivered'), 'rejected' => t.t('stRejected'),
  _ => t.t('stPending')};
class OrdersScreen extends StatelessWidget {
  final AppStore store;
  const OrdersScreen(this.store, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    if (store.orders.isEmpty) return EmptyState(t.t('noOrders'));
    return ListView.builder(
      padding: const EdgeInsets.all(16), itemCount: store.orders.length,
      itemBuilder: (_, i) => _OrderCard(store.orders[i], t, store));
  }
}
class _OrderCard extends StatelessWidget {
  final ShopOrder o; final Texts t; final AppStore store;
  const _OrderCard(this.o, this.t, this.store);
  @override
  Widget build(BuildContext context) {
    const steps = ['pending', 'preparing', 'shipped', 'delivered'];
    final idx = steps.indexOf(o.status);
    return Card(child: Padding(padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${o.createdAt.day}/${o.createdAt.month}/${o.createdAt.year}',
          style: const TextStyle(color: AppColors.muted)),
        for (final it in o.items)
          Text('${it.name} × ${it.qty}',
            style: const TextStyle(fontSize: 16)),
        Text('${t.t('total')}: ${o.total.toInt()} ${AppConfig.currencyAr}',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        Wrap(spacing: 8, children: [
          OutlinedButton.icon(
            onPressed: () => store.reorder(o),
            icon: const Icon(Icons.replay), label: Text(t.t('reorder'))),
          OutlinedButton.icon(
            onPressed: () => WhatsappService.share(Msg.invoice(
              o.id.substring(o.id.length - 6),
              o.items.map((e) => '${e.name} × ${e.qty}').join('\n'),
              o.total.toInt())),
            icon: const Icon(Icons.receipt),
            label: Text(t.t('shareInvoice'))),
        ]),
        const SizedBox(height: 10),
        if (o.status == 'rejected')
          Text(statusText(t, o.status),
            style: const TextStyle(color: AppColors.danger, fontSize: 16))
        else
          Row(children: [
            for (int i = 0; i < steps.length; i++) ...[
              Expanded(child: Column(children: [
                Icon(i <= idx ? Icons.check_circle : Icons.circle_outlined,
                  color: i <= idx ? AppColors.olive : AppColors.muted),
                Text(statusText(t, steps[i]),
                  style: const TextStyle(fontSize: 12)),
              ])),
              if (i < steps.length - 1)
                Expanded(child: Divider(
                  color: i < idx ? AppColors.olive : AppColors.beige,
                  thickness: 2)),
            ],
          ]),
      ])));
  }
}
