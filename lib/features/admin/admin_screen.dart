import 'package:flutter/material.dart'; import '../../core/texts/app_texts.dart';
import '../../core/theme/app_colors.dart'; import '../../core/theme/app_design.dart';
import '../../data/models/admin_account.dart'; import '../../data/store/app_store.dart';
import '../../data/store/store_admin_session.dart'; import '../../data/store/store_admin_accounts.dart';
import '../../data/store/store_settings.dart'; import 'admin_extra.dart';
import 'force_password.dart'; import 'admin_header.dart';
import 'admin_inventory.dart'; import 'admin_image_library.dart'; import 'admin_login.dart';
import 'admin_orders.dart'; import 'admin_products.dart';
import 'admin_report.dart'; import 'admin_settings.dart';

/// Professional owner dashboard: summary strip + clear icon tabs.
class AdminScreen extends StatefulWidget {
  final AppStore store;
  final bool unlocked;
  const AdminScreen(this.store, {super.key, this.unlocked = false});
  @override State<AdminScreen> createState() => _State();
}
class _State extends State<AdminScreen> {
  late bool unlocked = widget.store.adminSessionValid;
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
    if (s.currentAdmin?.mustChangePassword == true) {
      return ForcePasswordScreen(s, () => setState(() {}));
    }
    final allTabs = <(String, IconData, String, Widget)>[
      (AdminPermissions.orders, Icons.receipt_long,
        t.t('tabOrders'), AdminOrders(s)),
      (AdminPermissions.products, Icons.inventory_2,
        t.t('tabProducts'), AdminProducts(s)),
      (AdminPermissions.products, Icons.inventory,
        t.t('tabInventory'), AdminInventory(s)),
      (AdminPermissions.products, Icons.photo_library,
        t.t('tabImages'), AdminImageLibrary(s)),
      (AdminPermissions.reports, Icons.bar_chart,
        t.t('tabReports'), AdminReport(s)),
      (AdminPermissions.customers, Icons.people,
        t.t('tabCustomers'), AdminCustomers(s)),
      (AdminPermissions.coupons, Icons.local_offer,
        t.t('tabCoupons'), AdminCoupons(s)),
      (AdminPermissions.settings, Icons.settings,
        t.t('tabSettings'), AdminSettings(s)),
    ];
    final visible = allTabs.where((e) => s.adminCan(e.$1) ||
        (e.$1 == AdminPermissions.settings &&
            s.adminCan(AdminPermissions.admins))).toList();
    final tabs = visible.map((e) => (e.$2, e.$3)).toList();
    final pages = visible.map((e) => e.$4).toList();
    if (tab >= pages.length) tab = 0;
    return Scaffold(
      appBar: AppBar(title: Text(t.t('ownerDashboard'),
          style: const TextStyle(fontSize: AppDesign.adminFontTitle)),
        actions: [
          IconButton(icon: const Icon(Icons.password, size: 20),
            onPressed: () => changeOwnerPin(context, s)),
          IconButton(icon: const Icon(Icons.logout, size: 20),
            onPressed: () {
              s.logoutAdmin();
              Navigator.pop(context);
            }),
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
