import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../data/store/app_store.dart';
import '../../core/theme/app_colors.dart';
class TrustStrip extends StatelessWidget {
  final AppStore store;
  const TrustStrip(this.store, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    final custom = store.settings.trustText
        .split('\n').where((e) => e.trim().isNotEmpty).toList();
    final items = custom.isNotEmpty ? custom
        : [t.t('trust1'), t.t('trust2'), t.t('trust3'), t.t('trust4')];
    return SizedBox(height: 44, child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(width: 8),
      itemBuilder: (_, i) => Chip(
        avatar: const Icon(Icons.verified, size: 18, color: AppColors.olive),
        label: Text(items[i]),
        backgroundColor: AppColors.beige, side: BorderSide.none)));
  }
}
