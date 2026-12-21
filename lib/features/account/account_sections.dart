import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../core/texts/message_templates.dart';
import '../../core/theme/app_colors.dart';
import '../../data/services/platform_service.dart';
import '../../data/services/whatsapp_service.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_features.dart';
import '../../widgets/app_snack.dart';
class LoyaltyCard extends StatelessWidget {
  final AppStore store;
  const LoyaltyCard(this.store, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    return Card(color: AppColors.wood, child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.stars, color: AppColors.goldLight),
          const SizedBox(width: 8),
          Expanded(child: Text(
            '${t.t('loyalty')}: ${store.loyaltyPoints} ${t.t('points')}',
            style: const TextStyle(color: AppColors.goldLight,
              fontSize: 18, fontWeight: FontWeight.bold))),
        ]),
        Text(t.t('pointsHint'),
          style: const TextStyle(color: AppColors.beige)),
        const Divider(color: AppColors.beige),
        Text('${t.t('referral')} • ${t.t('referralHint')}',
          style: const TextStyle(color: AppColors.beige)),
        Wrap(spacing: 8, children: [
          Chip(label: Text('${t.t('yourCode')}: ${store.referralCode}')),
          TextButton.icon(
            onPressed: () async {
              await PlatformService.copy(store.referralCode);
              if (context.mounted) showAppSnack(context, t.t('copied'));
            },
            icon: const Icon(Icons.copy, color: AppColors.goldLight),
            label: Text(t.t('copy'),
              style: const TextStyle(color: AppColors.goldLight))),
          TextButton.icon(
            onPressed: () =>
              WhatsappService.share(Msg.referral(store.referralCode)),
            icon: const Icon(Icons.share, color: AppColors.goldLight),
            label: Text(t.t('share'),
              style: const TextStyle(color: AppColors.goldLight))),
        ]),
      ])));
  }
}
class FontSizeRow extends StatelessWidget {
  final AppStore store;
  const FontSizeRow(this.store, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    return Card(child: ListTile(
      leading: const Icon(Icons.text_fields),
      title: Text(t.t('fontSize')),
      trailing: Wrap(spacing: 4, children: [
        IconButton(tooltip: t.t('smaller'),
          icon: const Icon(Icons.remove),
          onPressed: () => store.setFontScale(store.fontScale - 0.1)),
        IconButton(tooltip: t.t('bigger'),
          icon: const Icon(Icons.add),
          onPressed: () => store.setFontScale(store.fontScale + 0.1)),
      ])));
  }
}
