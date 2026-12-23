import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_design.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_owner_auth.dart';
import '../../data/store/store_settings.dart';
import 'admin_extra.dart';
import 'force_password.dart';
import 'admin_header.dart';
import 'admin_login.dart';
import 'admin_orders.dart';
import 'admin_products.dart';
import 'admin_report.dart';
import 'admin_settings.dart';

/// Professional owner dashboard: summary strip + clear icon tabs.
class AdminScreen extends StatefulWidget {
  final AppStore store;
  final bool unlocked;
  const AdminScreen(this.store, {super.key, this.unlocked = false});
  @override State<AdminScreen> createState() => _State();
}
class _State extends State<AdminScreen> {
  late bool unlocked = widget.unlocked && !widget.store.ownerNeedsCode;
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final t = Texts(widget.store.arabic), s = widget.store;
    if (!unlocked) {
      return AdminLogin(s, () {
        setState(() => unlocked = true);
        s.pollSupabaseOrders(); s.pullCatalog();
      });
    }
    if (s.ownerMustChangePassword) {
      return ForcePasswordScreen(s, () => setState(() {}));
    }
    final tabs = <(IconData, String)>[
      (Icons.receipt_long, t.t('tabOrders')),
      (Icons.inventory_2, t.t('tabProducts')),
      (Icons.bar_chart, t.t('tabReports')),
      (Icons.people, t.t('tabCustomers')),
      (Icons.local_offer, t.t('tabCoupons')),
      (Icons.settings, t.t('tabSettings')),
    ];
    final pages = [AdminOrders(s), AdminProducts(s), AdminReport(s),
      AdminCustomers(s), AdminCoupons(s), AdminSettings(s)];
    return Scaffold(
      appBar: AppBar(title: Text(t.t('ownerDashboard'),
          style: const TextStyle(fontSize: AppDesign.adminFontTitle)),
        actions: [
          IconButton(icon: const Icon(Icons.password, size: 20),
            onPressed: () => changeOwnerPin(context, s)),
          IconButton(icon: const Icon(Icons.logout, size: 20),
            onPressed: () => setState(() => unlocked = false)),
        ]),
      body: ListenableBuilder(listenable: s, builder: (_, __) =>
        Column(children: [
          AdminSummary(s),
          SizedBox(height: 52, child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: tabs.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) => ChoiceChip(
              avatar: Icon(tabs[i].$1, size: 17,
                color: tab == i ? AppColors.white : AppColors.olive),
              label: Text(tabs[i].$2,
                style: const TextStyle(fontSize: AppDesign.adminFont)),
              selected: tab == i, showCheckmark: false,
              selectedColor: AppColors.olive,
              labelStyle: TextStyle(color: tab == i
                  ? AppColors.white : AppColors.ink),
              onSelected: (_) => setState(() => tab = i)))),
          if (s.adminAlerts.isNotEmpty)
            MaterialBanner(content: Text(s.adminAlerts.first,
                style: const TextStyle(fontSize: AppDesign.adminFont)),
              actions: [TextButton(onPressed: s.markAdminAlertsSeen,
                child: Text(t.t('ok')))]),
          Expanded(child: IndexedStack(index: tab, children: pages)),
        ])));
  }
}
