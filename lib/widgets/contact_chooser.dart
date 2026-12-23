import 'package:flutter/material.dart';
import '../core/texts/app_texts.dart';
import '../core/theme/app_colors.dart';
import '../data/services/contact_service.dart';
import '../data/store/app_store.dart';
import 'app_snack.dart';
/// One contact entry for the whole shop. Respects the admin choice:
/// WhatsApp only, Telegram only, or a clear chooser for both.
Future<void> showContact(
    BuildContext context, AppStore store, String message) async {
  final s = store.settings, t = Texts(store.arabic);
  if (s.useWhatsapp && !s.useTelegram) {
    ContactService.whatsapp(s, message); return;
  }
  if (s.useTelegram && !s.useWhatsapp) {
    await ContactService.telegram(s, message);
    if (context.mounted) showAppSnack(context, t.t('telegramCopied'));
    return;
  }
  if (!s.useWhatsapp && !s.useTelegram) {
    if (context.mounted) showAppSnack(context, t.t('noContactSet'));
    return;
  }
  await showModalBottomSheet<void>(context: context, builder: (c) =>
    SafeArea(child: Padding(padding: const EdgeInsets.all(16),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(t.t('chooseContact'), style: const TextStyle(
          fontSize: 19, fontWeight: FontWeight.bold, color: AppColors.ink)),
        const SizedBox(height: 14),
        SizedBox(width: double.infinity, height: 54,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.whatsapp,
              foregroundColor: AppColors.ink),
            onPressed: () {
              Navigator.pop(c); ContactService.whatsapp(s, message);
            },
            icon: const Icon(Icons.chat),
            label: Text(t.t('viaWhatsapp'),
              style: const TextStyle(fontSize: 17,
                fontWeight: FontWeight.bold)))),
        const SizedBox(height: 10),
        SizedBox(width: double.infinity, height: 54,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.telegram,
              foregroundColor: AppColors.white),
            onPressed: () async {
              Navigator.pop(c);
              await ContactService.telegram(s, message);
              if (context.mounted) {
                showAppSnack(context, t.t('telegramCopied'));
              }
            },
            icon: const Icon(Icons.send),
            label: Text(t.t('viaTelegram'),
              style: const TextStyle(fontSize: 17,
                fontWeight: FontWeight.bold)))),
      ]))));
}
