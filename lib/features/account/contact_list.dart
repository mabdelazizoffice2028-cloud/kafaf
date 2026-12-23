import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../core/texts/message_templates.dart';
import '../../core/theme/app_colors.dart';
import '../../data/services/contact_service.dart';
import '../../data/services/platform_service.dart';
import '../../data/store/app_store.dart';
import '../../widgets/contact_chooser.dart';
/// Customer contact list: only channels the admin enabled appear.
class ContactList extends StatelessWidget {
  final AppStore store;
  const ContactList(this.store, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic), s = store.settings;
    Widget tile(IconData i, String title, VoidCallback? tap,
        {String? sub, Color? color}) => ListTile(
      leading: Icon(i, color: color ?? AppColors.oliveDark),
      title: Text(title, overflow: TextOverflow.ellipsis),
      subtitle: sub == null ? null : Text(sub), onTap: tap);
    return Column(children: [
      if (s.useWhatsapp) tile(Icons.chat, s.whatsappDisplay,
        () => ContactService.whatsapp(s, Msg.storyAsk()),
        sub: t.t('viaWhatsapp')),
      if (s.useTelegram) tile(Icons.send,
        s.telegramDisplay.isEmpty ? s.telegram : s.telegramDisplay,
        () => showContact(context, store, Msg.storyAsk()),
        sub: t.t('viaTelegram'), color: AppColors.telegram),
      if (s.callPhone.isNotEmpty) tile(Icons.call, s.callPhone,
        () => PlatformService.openUrl('tel:${s.callPhone}')),
      if (s.address.isNotEmpty) tile(Icons.place, s.address, null),
      if (s.workingHours.isNotEmpty)
        tile(Icons.schedule, s.workingHours, null),
      if (s.facebook.isNotEmpty) tile(Icons.facebook, s.facebook,
        () => PlatformService.openUrl(s.facebook)),
      if (s.instagram.isNotEmpty) tile(Icons.camera_alt, s.instagram,
        () => PlatformService.openUrl(s.instagram)),
      if (s.website.isNotEmpty) tile(Icons.language, s.website,
        () => PlatformService.openUrl(s.website)),
      if (s.email.isNotEmpty) tile(Icons.email, s.email,
        () => PlatformService.openUrl('mailto:${s.email}')),
    ]);
  }
}
