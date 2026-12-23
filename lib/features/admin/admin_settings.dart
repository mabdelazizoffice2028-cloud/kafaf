import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_settings.dart';
import '../../widgets/app_snack.dart';
import '../../core/theme/app_design.dart';
import 'admin_contact.dart';
import 'admin_field.dart';
import 'admin_security.dart'; import 'admin_ui.dart';
import 'admin_texts.dart'; import 'admin_zones.dart';
/// Flexible owner settings: identity, contact, zones, loyalty, texts.
class AdminSettings extends StatefulWidget {
  final AppStore store; const AdminSettings(this.store, {super.key});
  @override State<AdminSettings> createState() => _State();
}
class _State extends State<AdminSettings> {
  late final s = widget.store.settings;
  late final name = TextEditingController(text: s.shopName);
  late final slogan = TextEditingController(text: s.slogan);
  late final wa = TextEditingController(text: s.whatsapp);
  late final waShow = TextEditingController(text: s.whatsappDisplay);
  late final email = TextEditingController(text: s.email);
  late final fb = TextEditingController(text: s.facebook);
  late final currency = TextEditingController(text: s.currency);
  late final freeOver = TextEditingController(
      text: s.freeShippingOver.toInt().toString());
  late final earn = TextEditingController(text: '${s.loyaltyEarnPer}');
  late final redeemPts = TextEditingController(
      text: '${s.loyaltyRedeemPoints}');
  late final redeemVal = TextEditingController(
      text: s.loyaltyRedeemValue.toInt().toString());
  @override void dispose() {
    for (final c in [name, slogan, wa, waShow, email, fb, currency,
      freeOver, earn, redeemPts, redeemVal]) { c.dispose(); }
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final t = Texts(widget.store.arabic);
    return ListView(padding: const EdgeInsets.all(AppDesign.adminPad), children: [
      AdminNote(t.t('waOrderNote'), icon: Icons.chat),
      const SizedBox(height: 10),
      adminTitle(t.t('shopIdentity')),
      adminField(name, t.t('shopName')),
      adminField(slogan, t.t('slogan')),
      adminField(wa, t.t('whatsappNum'), number: true),
      adminField(waShow, t.t('whatsappShow'), number: true),
      adminField(email, t.t('email')),
      adminField(fb, t.t('facebook')),
      adminField(currency, t.t('currency')),
      AdminContact(widget.store),
      adminTitle(t.t('paymentsLoyalty')),
      adminField(freeOver, t.t('freeOver'), number: true),
      adminField(earn, t.t('earnPer'), number: true),
      adminField(redeemPts, t.t('redeemPoints'), number: true),
      adminField(redeemVal, t.t('redeemValue'), number: true),
      adminTitle(t.t('notifyTitle')),
      adminSwitch(t.t('notifyInApp'), s.notifyInApp,
          (v) => setState(() => s.notifyInApp = v)),
      adminSwitch(t.t('notifyWhatsapp'), s.notifyWhatsapp,
          (v) => setState(() => s.notifyWhatsapp = v)),
      adminSwitch(t.t('supabaseNotify'), s.supabaseNotify,
          (v) => setState(() => s.supabaseNotify = v)),
      AdminNote(t.t('catalogSync'), icon: Icons.sync),
      const SizedBox(height: 10),
      OutlinedButton(onPressed: _poll, child: Text(t.t('pollOrders'))),
      ElevatedButton(onPressed: _save, child: Text(t.t('save'))),
      const SizedBox(height: 10),
      AdminSecurity(widget.store),
      AdminZones(widget.store),
      const Divider(height: 32),
      AdminTexts(widget.store),
    ]);
  }
  Future<void> _poll() async {
    final t = Texts(widget.store.arabic);
    final n = await widget.store.pollSupabaseOrders();
    if (mounted) showAppSnack(context,
        n > 0 ? '${t.t('newOrders')}: $n' : t.t('noNewOrders'));
  }
  void _save() {
    final t = Texts(widget.store.arabic);
    if (name.text.trim().isEmpty ||
        (s.contactMode != 'telegram' && wa.text.trim().isEmpty)) {
      showAppSnack(context, t.t('errSettings')); return;
    }
    s.shopName = name.text.trim(); s.slogan = slogan.text.trim();
    s.whatsapp = wa.text.replaceAll(RegExp(r'[^0-9]'), '');
    s.whatsappDisplay = waShow.text.trim(); s.email = email.text.trim();
    s.facebook = fb.text.trim(); s.currency = currency.text.trim();
    if (s.whatsappDisplay.isEmpty) s.whatsappDisplay = s.whatsapp;
    s.freeShippingOver = double.tryParse(freeOver.text) ?? 0;
    s.loyaltyEarnPer = int.tryParse(earn.text) ?? 10;
    s.loyaltyRedeemPoints = int.tryParse(redeemPts.text) ?? 100;
    s.loyaltyRedeemValue = double.tryParse(redeemVal.text) ?? 10;
    widget.store.saveSettings(s);
    showAppSnack(context, t.t('saved'));
  }
}
