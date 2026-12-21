import 'package:flutter/material.dart';
import '../core/config/app_config.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/responsive.dart';
import '../data/store/app_store.dart';
import '../data/store/store_persistence.dart';
import 'app_shell.dart';
class KafafApp extends StatefulWidget {
  const KafafApp({super.key});
  @override State<KafafApp> createState() => _State();
}
class _State extends State<KafafApp> {
  final store = AppStore();
  @override void initState() {
    super.initState();
    store.load();
  }
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (_, __) => MaterialApp(
      title: AppConfig.appNameAr, debugShowCheckedModeBanner: false,
      theme: buildKafafTheme(), home: AppShell(store),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: Responsive.textScaler(context, store.fontScale)),
        child: child ?? const SizedBox())));
}
