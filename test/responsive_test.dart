import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kafaf/app/app_shell.dart';
import 'package:kafaf/core/theme/app_theme.dart';
import 'package:kafaf/data/store/app_store.dart';
import 'package:kafaf/data/store/store_cart.dart';
import 'package:kafaf/features/admin/admin_settings.dart';
import 'package:kafaf/features/cart/checkout_screen.dart';
void main() {
  for (final size in [const Size(320, 640), const Size(800, 1280)]) {
    testWidgets('shop shell renders $size large text', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final s = AppStore();
      s.settings.announcementOn = true;
      s.settings.announcement = 'إعلان تجريبي طويل من صاحب المتجر للزبائن';
      await tester.pumpWidget(MaterialApp(
        theme: buildKafafTheme(),
        builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c).copyWith(
            textScaler: const TextScaler.linear(1.3)),
          child: child!),
        home: AppShell(s)));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.textContaining('إعلان تجريبي'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
    testWidgets('admin settings renders $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final s = AppStore();
      await tester.pumpWidget(MaterialApp(
        theme: buildKafafTheme(),
        home: Scaffold(body: AdminSettings(s))));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('بيانات المتجر'), findsOneWidget);
      await tester.scrollUntilVisible(
          find.text('وسائل التواصل والطلب').first, 300,
          scrollable: find.byType(Scrollable).first);
      expect(find.text('وسائل التواصل والطلب'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('checkout renders small width', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final s = AppStore();
    s.addToCart(s.products.first.id);
    await tester.pumpWidget(MaterialApp(
      theme: buildKafafTheme(), home: CheckoutScreen(s)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
  });
}
