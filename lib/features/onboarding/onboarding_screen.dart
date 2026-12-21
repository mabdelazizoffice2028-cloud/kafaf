import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../core/theme/app_colors.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_persistence.dart';
import '../../widgets/kafaf_logo.dart';
/// First-run only: 3 short screens, skippable, shown once.
class OnboardingScreen extends StatefulWidget {
  final AppStore store;
  const OnboardingScreen(this.store, {super.key});
  @override State<OnboardingScreen> createState() => _State();
}
class _State extends State<OnboardingScreen> {
  final page = PageController();
  int index = 0;
  void _done() {
    widget.store.seenOnboarding = true;
    widget.store.persist();
    widget.store.refresh();
  }
  @override
  Widget build(BuildContext context) {
    final t = Texts(widget.store.arabic);
    final pages = [
      (Icons.eco, t.t('onb1Title'), t.t('onb1Body')),
      (Icons.shopping_bag, t.t('onb2Title'), t.t('onb2Body')),
      (Icons.payments, t.t('onb3Title'), t.t('onb3Body')),
    ];
    return Directionality(
      textDirection:
          widget.store.arabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.cream,
        body: SafeArea(child: Column(children: [
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(onPressed: _done,
              child: Text(t.t('skip'),
                style: const TextStyle(fontSize: 17)))),
          Expanded(child: PageView.builder(
            controller: page, itemCount: pages.length,
            onPageChanged: (i) => setState(() => index = i),
            itemBuilder: (_, i) => SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(children: [
                const KafafLogo(size: 130),
                const SizedBox(height: 24),
                Icon(pages[i].$1, size: 64, color: AppColors.olive),
                const SizedBox(height: 16),
                Text(pages[i].$2, textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.brown)),
                const SizedBox(height: 12),
                Text(pages[i].$3, textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18, height: 1.7)),
              ])))),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (int i = 0; i < pages.length; i++)
              Container(width: i == index ? 22 : 9, height: 9,
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  color: i == index
                      ? AppColors.gold : AppColors.beige)),
          ]),
          Padding(padding: const EdgeInsets.all(20),
            child: SizedBox(width: double.infinity, height: 56,
              child: ElevatedButton(
                onPressed: index == pages.length - 1 ? _done
                    : () => page.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut),
                child: Text(index == pages.length - 1
                    ? t.t('startShopping') : t.t('next'),
                  style: const TextStyle(fontSize: 18))))),
        ]))));
  }
}
