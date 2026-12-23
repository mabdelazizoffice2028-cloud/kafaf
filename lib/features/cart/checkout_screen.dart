import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../core/texts/message_templates.dart';
import '../../data/models/saved_address.dart';
import '../../widgets/contact_chooser.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_features.dart';
import '../../data/store/store_orders.dart'; import '../../data/store/store_sync.dart';
import '../../widgets/app_snack.dart'; import 'checkout_sections.dart';
class CheckoutScreen extends StatefulWidget {
  final AppStore store; const CheckoutScreen(this.store, {super.key});
  @override State<CheckoutScreen> createState() => _State(); }
class _State extends State<CheckoutScreen> {
  final name = TextEditingController(), phone = TextEditingController(),
      address = TextEditingController(), notes = TextEditingController(),
      gift = TextEditingController();
  @override void initState() { super.initState();
    final c = widget.store.currentCustomer;
    if (c != null) { name.text = c.name; phone.text = c.phone;
      address.text = c.address; } }
  bool saveAddr = false, busy = false;
  @override void dispose() {
    for (final c in [name, phone, address, notes, gift]) { c.dispose(); }
    super.dispose(); }
  @override Widget build(BuildContext context) {
    final store = widget.store, t = Texts(store.arabic);
    return Scaffold(appBar: AppBar(title: Text(t.t('checkout'))),
      body: ListenableBuilder(listenable: store, builder: (_, __) =>
        ListView(padding: const EdgeInsets.all(16), children: [
          CheckoutSections(store, (a) {
            name.text = a.name; phone.text = a.phone;
            address.text = a.address;
            store.setGovernorate(a.governorate);
          }), _field(name, t.t('yourName')), _field(phone, t.t('phone'), phone: true),
          _field(address, t.t('address'), hint: t.t('addressHint')), _field(notes, t.t('notes')),
          _field(gift, t.t('gift')), CheckboxListTile(value: saveAddr,
            onChanged: (v) => setState(() => saveAddr = v ?? false),
            title: Text(t.t('addAddress'))),
          Padding(padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(t.t('waOrderNote'))),
          CheckoutTotals(store),
          const SizedBox(height: 16), ElevatedButton(onPressed: busy ? null : _submit,
            child: Text(busy ? '...' : t.t('placeOrder'))), ])));
  }
  Widget _field(TextEditingController c, String label,
      {bool phone = false, String? hint}) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(controller: c,
      keyboardType: phone ? TextInputType.phone : TextInputType.text,
      autofillHints: phone ? const [AutofillHints.telephoneNumber] : null,
      decoration: InputDecoration(labelText: label, hintText: hint)));
  Future<void> _submit() async {
    final store = widget.store, t = Texts(store.arabic);
    if (store.cart.isEmpty) {
      showAppSnack(context, t.t('errEmptyCart')); return; }
    if (!store.settings.storeOpen) {
      showAppSnack(context, t.t('storeClosed')); return; }
    if (store.settings.minOrder > 0 &&
        store.subtotal < store.settings.minOrder) {
      showAppSnack(context, '${t.t('minOrderMsg')} '
        '${store.settings.minOrder.toInt()} ${store.currency}'); return; }
    if (name.text.trim().isEmpty || address.text.trim().isEmpty) {
      showAppSnack(context, t.t('fillRequired')); return; }
    var digits = phone.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('0020')) digits = digits.substring(2);
    if (digits.startsWith('20') && digits.length == 12) {
      digits = '0${digits.substring(2)}'; }
    if (!RegExp(r'^01[0-9]{9}$').hasMatch(digits)) {
      showAppSnack(context, t.t('errPhone')); return; }
    setState(() => busy = true);
    try {
      final itemsText = store.cart.entries.map((e) =>
        '${store.byId(e.key)!.nameAr} × ${e.value}').join('\n');
      final order = await store.placeOrder(name.text.trim(), digits,
        address.text.trim(), notes.text.trim(), 'whatsapp_cod',
        gift: gift.text.trim(), gov: store.governorate);
      if (saveAddr) store.saveAddress(SavedAddress(id: order.id,
        label: order.governorate, name: order.name, phone: order.phone,
        governorate: order.governorate, address: order.address));
      if (store.settings.notifyWhatsapp && mounted) {
        await showContact(context, store,
          Msg.order(itemsText, order.total.toInt(),
          order.name, order.phone, order.address,
          order.zoneName.isEmpty ? order.governorate : order.zoneName,
          order.gift,
          shipping: order.feeIsRange
              ? '${order.feeMin.toInt()}-${order.feeMax.toInt()} ${store.currency}'
              : '${order.shippingFee.toInt()} ${store.currency}'));
      }
      store.flushSync();
      if (!mounted) return;
      await showDialog(context: context, builder: (_) => AlertDialog(
        content: Text(t.t('orderDone')),
        actions: [TextButton(onPressed: () => Navigator.pop(context),
          child: Text(t.t('ok')))]));
      if (mounted) Navigator.pop(context);
    } catch (_) { if (mounted) showAppSnack(context, t.t('errGeneric'));
    } finally { if (mounted) setState(() => busy = false); }
  }
}
