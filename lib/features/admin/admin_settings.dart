import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_settings.dart';
import '../../widgets/app_snack.dart';
import 'admin_field.dart';
import 'admin_texts.dart';
import 'admin_zones.dart';
/// Strong flexible owner settings (like PM System): identity, contact,
/// zones/pickup, payments, loyalty, notifications, editable texts.
class AdminSettings extends StatefulWidget {
  final AppStore store;
  const AdminSettings(this.store, {super.key});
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
  late final freeOver =
      TextEditingController(text: s.freeShippingOver.toInt().toString());
  late final earn =
      TextEditingController(text: s.loyaltyEarnPer.toString());
  late final redeemPts =
      TextEditingController(text: s.loyaltyRedeemPoints.toString());
  late final redeemVal =
      TextEditingController(text: s.loyaltyRedeemValue.toInt().toString());
  @override
  Widget build(BuildContext context) {
    final t = Texts(widget.store.arabic);
    return ListView(padding: const EdgeInsets.all(16), children: [
      adminTitle(t.t('shopIdentity')),
      adminField(name, t.t('shopName')),
      adminField(slogan, t.t('slogan')),
      adminField(wa, t.t('whatsappNum'), number: true),
      adminField(waShow, t.t('whatsappShow'), number: true),
      adminField(email, t.t('email')),
      adminField(fb, t.t('facebook')),
      adminField(currency, t.t('currency')),
      adminTitle(t.t('paymentsLoyalty')),
      SwitchListTile(value: s.codEnabled, title: Text(t.t('codOn')),
        onChanged: (v) => setState(() => s.codEnabled = v)),
      SwitchListTile(value: s.transferEnabled,
        title: Text(t.t('transferOn')),
        onChanged: (v) => setState(() => s.transferEnabled = v)),
      adminField(freeOver, t.t('freeOver'), number: true),
      adminField(earn, t.t('earnPer'), number: true),
      adminField(redeemPts, t.t('redeemPoints'), number: true),
      adminField(redeemVal, t.t('redeemValue'), number: true),
      adminTitle(t.t('notifyTitle')),
      SwitchListTile(value: s.notifyInApp, title: Text(t.t('notifyInApp')),
        onChanged: (v) => setState(() => s.notifyInApp = v)),
      SwitchListTile(value: s.notifyWhatsapp,
        title: Text(t.t('notifyWhatsapp')),
        onChanged: (v) => setState(() => s.notifyWhatsapp = v)),
      SwitchListTile(value: s.supabaseNotify,
        title: Text(t.t('supabaseNotify')),
        onChanged: (v) => setState(() => s.supabaseNotify = v)),
      OutlinedButton(onPressed: _poll, child: Text(t.t('pollOrders'))),
      const SizedBox(height: 12),
      ElevatedButton(onPressed: _save, child: Text(t.t('save'))),
      const Divider(height: 32),
      AdminZones(widget.store),
      const Divider(height: 32),
      AdminTexts(widget.store),
    ]);
  }
  Future<void> _poll() async {
    final t = Texts(widget.store.arabic);
    final n = await widget.store.pollSupabaseOrders();
    if (mounted) {
      showAppSnack(context,
          n > 0 ? '${t.t('newOrders')}: $n' : t.t('noNewOrders'));
    }
  }
  void _save() {
    final t = Texts(widget.store.arabic);
    if (name.text.trim().isEmpty || wa.text.trim().isEmpty) {
      showAppSnack(context, t.t('errSettings')); return;
    }
    s.shopName = name.text.trim(); s.slogan = slogan.text.trim();
    s.whatsapp = wa.text.replaceAll(RegExp(r'[^0-9]'), '');
    s.whatsappDisplay = waShow.text.trim(); s.email = email.text.trim();
    s.facebook = fb.text.trim(); s.currency = currency.text.trim();
    s.freeShippingOver = double.tryParse(freeOver.text) ?? 0;
    s.loyaltyEarnPer = int.tryParse(earn.text) ?? 10;
    s.loyaltyRedeemPoints = int.tryParse(redeemPts.text) ?? 100;
    s.loyaltyRedeemValue = double.tryParse(redeemVal.text) ?? 10;
    widget.store.saveSettings(s);
    showAppSnack(context, t.t('saved'));
  }
}
