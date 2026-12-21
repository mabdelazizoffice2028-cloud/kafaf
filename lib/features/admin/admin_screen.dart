import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/texts/app_texts.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_persistence.dart';
import 'admin_extra.dart';
import 'admin_orders.dart';
import 'admin_products.dart';
import 'admin_report.dart';
import 'admin_settings.dart';
import '../../data/store/store_settings.dart';
import '../../widgets/kafaf_logo.dart';
class AdminScreen extends StatefulWidget {
  final AppStore store;
  const AdminScreen(this.store, {super.key});
  @override State<AdminScreen> createState() => _State();
}
class _State extends State<AdminScreen> {
  bool unlocked = false;
  final pin = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final t = Texts(widget.store.arabic);
    if (!unlocked) {
      return Scaffold(appBar: AppBar(title: Text(t.t('ownerLogin'))),
        body: Padding(padding: const EdgeInsets.all(24),
          child: Column(mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Center(child: KafafLogo(size: 110)),
              Text(t.t('ownerHint'), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              TextField(controller: pin, obscureText: true,
                keyboardType: TextInputType.number, textAlign: TextAlign.center,
                decoration: InputDecoration(hintText: t.t('pin'))),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: () {
                if (pin.text == widget.store.adminPin) {
                  setState(() => unlocked = true);
                  widget.store.pollSupabaseOrders();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(t.t('pinWrong'))));
                }
              }, child: Text(t.t('enter'))),
              Text(t.t('pinHint'),
                style: const TextStyle(color: AppColors.grey)),
            ])));
    }
    return DefaultTabController(length: 6, child: Scaffold(
      appBar: AppBar(title: Text(t.t('ownerDashboard')), actions: [
        IconButton(icon: const Icon(Icons.password),
          onPressed: () => _changePin(context)),
      ], bottom: TabBar(isScrollable: true, tabs: [
        Tab(child: Badge(
          isLabelVisible: widget.store.unreadAdminOrders > 0,
          label: Text('${widget.store.unreadAdminOrders}'),
          child: Text(t.t('tabOrders')))), Tab(text: t.t('tabProducts')),
        Tab(text: t.t('tabReports')), Tab(text: t.t('tabCustomers')),
        Tab(text: t.t('tabCoupons')), Tab(text: t.t('tabSettings')),
      ])),
      body: ListenableBuilder(listenable: widget.store, builder: (_, __) =>
        Column(children: [
          if (widget.store.adminAlerts.isNotEmpty)
            MaterialBanner(
              content: Text(widget.store.adminAlerts.first),
              actions: [TextButton(
                onPressed: widget.store.markAdminAlertsSeen,
                child: Text(t.t('ok')))]),
          Expanded(child: TabBarView(children: [
          AdminOrders(widget.store),
          AdminProducts(widget.store),
          AdminReport(widget.store),
          AdminCustomers(widget.store),
          AdminCoupons(widget.store),
          AdminSettings(widget.store),
        ])),
        ]))));
  }
  void _changePin(BuildContext context) {
    final c = TextEditingController();
    showDialog(context: context, builder: (_) => AlertDialog(
      title: Text(Texts(widget.store.arabic).t('newPin')),
      content: TextField(controller: c, keyboardType: TextInputType.number),
      actions: [TextButton(onPressed: () {
        if (c.text.trim().length >= 4) {
          widget.store.adminPin = c.text.trim();
          widget.store.persist();
        }
        Navigator.pop(context);
      }, child: Text(Texts(widget.store.arabic).t('save')))]));
  }
}
