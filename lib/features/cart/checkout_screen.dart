import 'package:flutter/material.dart';
import '../../core/config/app_config.dart';
import '../../core/texts/app_texts.dart';
import '../../data/services/whatsapp_service.dart';
import '../../data/store/app_store.dart';
class CheckoutScreen extends StatefulWidget {
  final AppStore store;
  const CheckoutScreen(this.store, {super.key});
  @override State<CheckoutScreen> createState() => _State();
}
class _State extends State<CheckoutScreen> {
  final name = TextEditingController(), phone = TextEditingController();
  final address = TextEditingController(), notes = TextEditingController();
  String payment = 'cash';
  @override
  Widget build(BuildContext context) {
    final t = Texts(widget.store.arabic);
    return Scaffold(appBar: AppBar(title: Text(t.t('checkout'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _field(name, t.t('yourName')),
        _field(phone, t.t('phone'), phone: true),
        _field(address, t.t('address')),
        _field(notes, t.t('notes')),
        RadioListTile(value: 'cash', groupValue: payment,
          title: Text(t.t('cash')),
          onChanged: (v) => setState(() => payment = v!)),
        RadioListTile(value: 'transfer', groupValue: payment,
          title: Text(t.t('transfer')),
          onChanged: (v) => setState(() => payment = v!)),
        const SizedBox(height: 8),
        Text('${t.t('total')}: ${widget.store.total.toInt()} '
          '${AppConfig.currencyAr}',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: _submit, child: Text(t.t('placeOrder'))),
      ]));
  }
  Widget _field(TextEditingController c, String hint, {bool phone = false}) =>
    Padding(padding: const EdgeInsets.only(bottom: 12),
      child: TextField(controller: c,
        keyboardType: phone ? TextInputType.phone : TextInputType.text,
        decoration: InputDecoration(hintText: hint)));
  Future<void> _submit() async {
    final t = Texts(widget.store.arabic);
    if (name.text.trim().isEmpty || phone.text.trim().isEmpty ||
        address.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.t('fillRequired'))));
      return;
    }
    final itemsText = widget.store.cart.entries.map((e) {
      final p = widget.store.byId(e.key)!;
      return '${p.nameAr} × ${e.value}';
    }).join('\n');
    final order = await widget.store.placeOrder(name.text.trim(),
      phone.text.trim(), address.text.trim(), notes.text.trim(), payment);
    WhatsappService.order('طلب جديد من تطبيق كفاف\n$itemsText\n'
      'الإجمالي: ${order.total.toInt()} جنيه\n'
      'الاسم: ${order.name}\nالموبايل: ${order.phone}\n'
      'العنوان: ${order.address}');
    if (!mounted) return;
    await showDialog(context: context, builder: (_) => AlertDialog(
      content: Text(t.t('orderDone')),
      actions: [TextButton(onPressed: () => Navigator.pop(context),
        child: const Text('تمام'))]));
    if (mounted) Navigator.pop(context);
  }
}
