import 'package:flutter/material.dart';
import '../core/texts/app_texts.dart';
import '../core/theme/app_colors.dart';
import '../data/store/app_store.dart';
/// Admin announcement + closed-store banner. Both fully admin-set.
class ShopBanner extends StatelessWidget {
  final AppStore store;
  const ShopBanner(this.store, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic), s = store.settings;
    Widget bar(Color bg, IconData icon, String text) => Material(
      color: bg, child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        child: Row(children: [
          Icon(icon, color: AppColors.cream),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(
            color: AppColors.cream, fontSize: 15,
            fontWeight: FontWeight.bold)))])));
    return Column(mainAxisSize: MainAxisSize.min, children: [
      if (s.announcementOn && s.announcement.isNotEmpty)
        bar(AppColors.oliveDark, Icons.campaign, s.announcement),
      if (!s.storeOpen)
        bar(AppColors.danger, Icons.storefront, t.t('storeClosed')),
    ]);
  }
}
