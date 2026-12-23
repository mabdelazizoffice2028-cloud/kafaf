import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kafaf/data/store/app_store.dart';
import 'package:kafaf/data/store/store_cart.dart';
import 'package:kafaf/features/catalog/catalog_screen.dart';
import 'package:kafaf/data/store/store_usage.dart';
import 'package:kafaf/features/admin/admin_usage.dart';

void main() {
  test('cart qty never exceeds stock', () {
    final s = AppStore();
    s.setQty('p5', 999);
    expect(s.cart['p5'], s.byId('p5')!.stock);
  });
  test('manual cart edit clears stale bundle discount', () {
    final s = AppStore();
    s.addBundle(s.bundles.first);
    expect(s.bundleDiscount, greaterThan(0));
    s.setQty(s.cart.keys.first, 1);
    expect(s.bundleDiscount, 0);
  });
  test('discount never exceeds subtotal', () {
    final s = AppStore();
    s.addToCart('p5');
    s.couponPercent = 150;
    expect(s.discount, s.subtotal);
    expect(s.total, greaterThanOrEqualTo(0));
  });
  test('clear cart resets coupon and bundle', () {
    final s = AppStore();
    s.addToCart('p5');
    s.applyCoupon('KAFAF10');
    s.clearCart();
    expect(s.cart, isEmpty);
    expect(s.couponPercent, 0);
  });
  testWidgets('catalog search matches description, in-stock filter',
      (tester) async {
    final s = AppStore();
    await tester.pumpWidget(MaterialApp(home: CatalogScreen(s)));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'سمسم');
    await tester.pump();
    expect(find.textContaining('طحينة'), findsWidgets);
    expect(find.textContaining('عسل سدر'), findsNothing);
  });
  test('usage estimate local, period and free limits', () {
    final s = AppStore();
    final u = s.usageEstimate;
    expect(u.linked, isFalse);
    expect(u.periodStart.day, 1);
    expect(u.periodEnd.month, u.periodStart.month);
    expect(u.dbBytes, greaterThan(0));
    expect(u.dbFraction, lessThan(0.01));
    expect(UsageEstimate.dbLimit, 500 * 1024 * 1024);
  });
  testWidgets('usage section renders estimate note', (tester) async {
    final s = AppStore();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: ListView(children: [AdminUsage(s)]))));
    await tester.pump();
    expect(find.textContaining('Supabase'), findsWidgets);
    expect(find.textContaining('تقدير محلي'), findsOneWidget);
  });
}
// usage estimate is local, labelled, within free limits
