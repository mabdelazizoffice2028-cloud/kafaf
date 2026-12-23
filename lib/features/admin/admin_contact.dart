import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_settings.dart';
import '../../widgets/app_snack.dart';
import 'admin_field.dart';
import 'admin_ui.dart';
/// Contact channels + store control. Admin changes WhatsApp number,
/// Telegram, mode (both/WhatsApp only/Telegram only) and every shop
/// contact value here; no code change ever needed.
class AdminContact extends StatefulWidget {
  final AppStore store;
  const AdminContact(this.store, {super.key});
  @override State<AdminContact> createState() => _State();
}
class _State extends State<AdminContact> {
  late final s = widget.store.settings;
  late final tg = TextEditingController(text: s.telegram);
  late final tgShow = TextEditingController(text: s.telegramDisplay);
  late final call = TextEditingController(text: s.callPhone);
  late final insta = TextEditingController(text: s.instagram);
  late final web = TextEditingController(text: s.website);
  late final addr = TextEditingController(text: s.address);
  late final hours = TextEditingController(text: s.workingHours);
  late final announce = TextEditingController(text: s.announcement);
  late final maxImg = TextEditingController(text: '${s.maxProductImages}');
  late final lowStock = TextEditingController(
      text: s.lowStockThreshold.toInt().toString());
  late final minOrd = TextEditingController(
      text: s.minOrder.toInt().toString());
  @override void dispose() {
    for (final c in [tg, tgShow, call, insta, web, addr, hours,
      announce, minOrd]) { c.dispose(); }
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final t = Texts(widget.store.arabic);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      adminTitle(t.t('contactTitle')),
      AdminNote(t.t('contactHint'), icon: Icons.contact_phone),
      const SizedBox(height: 10),
      DropdownButtonFormField<String>(value: s.contactMode, isExpanded: true,
        decoration: InputDecoration(labelText: t.t('contactMode')),
        items: [
          DropdownMenuItem(value: 'both', child: Text(t.t('modeBoth'))),
          DropdownMenuItem(value: 'whatsapp',
              child: Text(t.t('modeWhatsapp'))),
          DropdownMenuItem(value: 'telegram',
              child: Text(t.t('modeTelegram')))],
        onChanged: (v) => setState(() => s.contactMode = v ?? 'both')),
      const SizedBox(height: 10),
      adminField(tg, t.t('telegram')),
      adminField(tgShow, t.t('telegramShow')),
      adminField(call, t.t('callPhone'), number: true),
      adminField(insta, t.t('instagram')),
      adminField(web, t.t('website')),
      adminField(addr, t.t('shopAddress')),
      adminField(hours, t.t('workingHours')),
      adminTitle(t.t('storeControl')),
      adminSwitch(t.t('storeOpen'), s.storeOpen,
        (v) => setState(() => s.storeOpen = v)),
      adminSwitch(t.t('announcementOn'), s.announcementOn,
        (v) => setState(() => s.announcementOn = v)),
      adminField(announce, t.t('announcement'), lines: 2),
      adminSwitch(t.t('showContactFab'), s.showContactFab,
        (v) => setState(() => s.showContactFab = v)),
      adminField(minOrd, t.t('minOrder'), number: true),
      adminField(maxImg, t.t('maxImages'), number: true),
      adminField(lowStock, t.t('lowStockThreshold'), number: true),
      adminSwitch(t.t('showDiscountBadge'), s.showDiscountBadge,
        (v) => setState(() => s.showDiscountBadge = v)),
      adminSwitch(t.t('showLowStock'), s.showLowStock,
        (v) => setState(() => s.showLowStock = v)),
      OutlinedButton(onPressed: _save, child: Text(t.t('save'))),
    ]);
  }
  void _save() {
    final t = Texts(widget.store.arabic);
    if (s.contactMode != 'whatsapp' && tg.text.trim().isEmpty) {
      showAppSnack(context, t.t('errSettings')); return;
    }
    s.telegram = tg.text.trim(); s.telegramDisplay = tgShow.text.trim();
    s.callPhone = call.text.trim(); s.instagram = insta.text.trim();
    s.website = web.text.trim(); s.address = addr.text.trim();
    s.workingHours = hours.text.trim();
    s.announcement = announce.text.trim();
    s.minOrder = double.tryParse(minOrd.text) ?? 0;
    s.maxProductImages = int.tryParse(maxImg.text) ?? 0;
    s.lowStockThreshold = double.tryParse(lowStock.text) ?? 0;
    if (s.telegramDisplay.isEmpty) s.telegramDisplay = s.telegram;
    widget.store.saveSettings(s);
    showAppSnack(context, t.t('saved'));
  }
}
