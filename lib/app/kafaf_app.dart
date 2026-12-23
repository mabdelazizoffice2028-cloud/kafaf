import 'package:flutter/material.dart';
import '../core/config/app_config.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/responsive.dart';
import '../data/store/app_store.dart';
import '../data/store/store_persistence.dart';
import '../data/store/store_settings.dart';
import 'app_shell.dart';
import '../features/onboarding/onboarding_screen.dart';
import 'splash_screen.dart';
class KafafApp extends StatefulWidget {
  const KafafApp({super.key});
  @override State<KafafApp> createState() => _State();
}
class _State extends State<KafafApp> {
  final store = AppStore();
  bool splash = true;
  @override void initState() {
    super.initState();
    // Cached catalog shows instantly; version check updates only
    // when the admin changed data (no full download every open).
    store.load().then((_) => store.pullCatalog());
    Future.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => splash = false);
    });
  }
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (_, __) => MaterialApp(
      title: AppConfig.appNameAr, debugShowCheckedModeBanner: false,
      theme: buildKafafTheme(),
      home: splash || !store.loaded
          ? const SplashScreen()
          : store.seenOnboarding
              ? AppShell(store) : OnboardingScreen(store),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: Responsive.textScaler(context, store.fontScale)),
        child: child ?? const SizedBox())));
}
