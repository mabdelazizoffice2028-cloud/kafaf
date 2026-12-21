import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../data/store/app_store.dart';
import '../data/store/store_persistence.dart';
import 'app_shell.dart';
class KafafApp extends StatefulWidget {
  const KafafApp({super.key});
  @override State<KafafApp> createState() => _State();
}
class _State extends State<KafafApp> {
  final store = AppStore();
  @override void initState() { super.initState(); store.load(); }
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (_, __) => MaterialApp(
      title: 'كفاف', debugShowCheckedModeBanner: false,
      theme: buildKafafTheme(), home: AppShell(store)));
}
