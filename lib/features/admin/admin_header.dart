import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_design.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_admin.dart';
import '../../data/store/store_owner_auth.dart';
import '../../data/store/store_persistence.dart';

/// Dashboard summary strip + PIN change (revokes device trust).
class AdminSummary extends StatelessWidget {
  final AppStore store;
  const AdminSummary(this.store, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    final items = [
      (t.t('salesMonth'), '${store.monthSales.toInt()} ${store.currency}'),
      (t.t('ordersMonth'), '${store.monthOrderCount}'),
      (t.t('unreadOrders'), '${store.unreadAdminOrders}'),
    ];
    return Container(color: AppColors.wood,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      child: Row(children: [
        for (final e in items) Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(e.$1, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: AppDesign.adminFontSmall,
                color: AppColors.goldLight)),
            Text(e.$2, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14.5,
                fontWeight: FontWeight.w800, color: AppColors.white)),
          ])),
      ]));
  }
}
void changeOwnerPin(BuildContext context, AppStore store) {
  final c = TextEditingController();
  showDialog(context: context, builder: (_) => AlertDialog(
    title: Text(Texts(store.arabic).t('newPin')),
    content: TextField(controller: c, keyboardType: TextInputType.number),
    actions: [TextButton(onPressed: () {
      if (c.text.trim().length >= 4) {
        store.adminPin = c.text.trim();
        store.revokeOwnerTrust();
        store.persist();
      }
      Navigator.pop(context);
    }, child: Text(Texts(store.arabic).t('save')))]));
}
