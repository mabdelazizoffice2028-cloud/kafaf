import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_persistence.dart';
import 'admin_orders.dart';
import 'admin_products.dart';
import 'admin_report.dart';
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
      return Scaffold(appBar: AppBar(title: Text(t.t('admin'))),
        body: Padding(padding: const EdgeInsets.all(24),
          child: Column(mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock, size: 56),
              const SizedBox(height: 16),
              TextField(controller: pin, obscureText: true,
                keyboardType: TextInputType.number, textAlign: TextAlign.center,
                decoration: const InputDecoration(hintText: 'الرقم السري')),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: () {
                if (pin.text == widget.store.adminPin) {
                  setState(() => unlocked = true);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('الرقم السري غلط')));
                }
              }, child: const Text('دخول')),
              const Text('الرقم الافتراضي 1234، غيّره من داخل اللوحة',
                style: TextStyle(color: Colors.grey)),
            ])));
    }
    return DefaultTabController(length: 3, child: Scaffold(
      appBar: AppBar(title: Text(t.t('admin')), actions: [
        IconButton(icon: const Icon(Icons.password),
          onPressed: () => _changePin(context)),
      ], bottom: const TabBar(tabs: [
        Tab(text: 'الطلبات'), Tab(text: 'المنتجات'), Tab(text: 'التقارير'),
      ])),
      body: ListenableBuilder(listenable: widget.store, builder: (_, __) =>
        TabBarView(children: [
          AdminOrders(widget.store),
          AdminProducts(widget.store),
          AdminReport(widget.store),
        ]))));
  }
  void _changePin(BuildContext context) {
    final c = TextEditingController();
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('رقم سري جديد'),
      content: TextField(controller: c, keyboardType: TextInputType.number),
      actions: [TextButton(onPressed: () {
        if (c.text.trim().length >= 4) {
          widget.store.adminPin = c.text.trim();
          widget.store.persist();
        }
        Navigator.pop(context);
      }, child: const Text('حفظ'))]));
  }
}
