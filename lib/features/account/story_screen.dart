import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../core/theme/app_colors.dart';
import '../../data/store/app_store.dart';
import '../../widgets/kafaf_logo.dart';
import 'about_sections.dart';
/// Story/trust page; all wording/contact from owner settings.
class StoryScreen extends StatelessWidget {
  final AppStore store;
  const StoryScreen(this.store, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic), s = store.settings;
    final trust = s.trustText.isEmpty
        ? [t.t('trust1'), t.t('trust2'), t.t('trust3'), t.t('trust4')]
        : s.trustText.split('\n').where((e) => e.trim().isNotEmpty);
    return Scaffold(
      appBar: AppBar(title: Text(t.t('aboutKafaf'))),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const Center(child: KafafLogo(size: 140)),
        const SizedBox(height: 16),
        ClipRRect(borderRadius: BorderRadius.circular(20),
          child: Image.asset('assets/images/products_honey.jpg',
            height: 220, fit: BoxFit.contain)),
        const SizedBox(height: 16),
        Text(t.t('storyTitle'), style: const TextStyle(
          fontSize: 26, fontWeight: FontWeight.bold,
          color: AppColors.brown)),
        const SizedBox(height: 10),
        Text(s.storyText.isEmpty ? t.t('storyBody') : s.storyText,
          style: const TextStyle(fontSize: 18, height: 1.8)),
        const SizedBox(height: 16),
        for (final x in trust)
          ListTile(
            leading: const Icon(Icons.verified, color: AppColors.olive),
            title: Text(x, style: const TextStyle(fontSize: 17))),
        const SizedBox(height: 12),
        AboutSections(store),
      ]));
  }
}
