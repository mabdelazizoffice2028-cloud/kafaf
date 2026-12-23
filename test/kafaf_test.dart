import 'package:flutter_test/flutter_test.dart';
import 'package:kafaf/data/models/review.dart';
import 'package:kafaf/data/store/app_store.dart';
import 'package:kafaf/data/store/store_cart.dart';
import 'package:flutter/material.dart';
import 'package:kafaf/app/kafaf_app.dart';
import 'package:kafaf/data/models/saved_address.dart';
import 'package:kafaf/data/store/store_admin.dart';
import 'package:kafaf/data/store/store_features.dart';
import 'package:kafaf/data/store/store_orders.dart';
import 'package:kafaf/data/store/store_settings.dart';

void main() {
  test('seed catalog has Hamada products and prices', () {
    final s = AppStore();
    expect(s.products.length, 9);
    expect(s.byId('p3')!.price, 450);
    expect(s.byId('p6')!.price, 200);
    expect(s.byId('p9')!.price, 500);
  });
  test('cart totals, free shipping and coupon', () {
    final s = AppStore();
    s.selectZone('cairo');
    s.addToCart('p5');
    expect(s.subtotal, 100);
    expect(s.shipping, 50);
    s.addToCart('p5');
    expect(s.shipping, 0);
    expect(s.applyCoupon('KAFAF10'), isFalse); // none invented
    s.upsertCoupon('KAFAF10', 10);
    expect(s.applyCoupon('KAFAF10'), isTrue);
    expect(s.discount, 20);
    expect(s.applyCoupon('WRONG'), isFalse);
  });
  test('order placement clears cart and reduces stock', () async {
    final s = AppStore();
    final before = s.byId('p1')!.stock;
    s.addToCart('p1');
    final o = await s.placeOrder('أحمد', '0100', 'القاهرة', '', 'cash');
    expect(o.total, 230);
    expect(s.cart.isEmpty, isTrue);
    expect(s.byId('p1')!.stock, before); // pending: no deduct yet
    s.setOrderStatus(o, 'preparing'); // admin confirms
    expect(s.byId('p1')!.stock, before - 1);
    expect(s.orders.length, 1);
  });
  test('favorites and reviews', () {
    final s = AppStore();
    s.toggleFav('p2');
    expect(s.favorites.contains('p2'), isTrue);
    s.addReview(const Review('p2', 'سارة', 5, 'ممتاز'));
    expect(s.reviews.length, 1);
  });
  extraTests();
}


void extraTests() {
  test('bundle discount and delivery fee by governorate', () {
    final s = AppStore();
    s.addBundle(s.bundles.first);
    expect(s.bundleDiscount, 56);
    expect(s.shipping, 0);
    final s2 = AppStore();
    s2.selectZone('alex');
    s2.addToCart('p5');
    expect(s2.shipping, 60);
  });
  test('loyalty points earn and redeem', () async {
    final s = AppStore();
    s.loyaltyPoints = 200;
    s.setUsePoints(true);
    s.addToCart('p2');
    expect(s.pointsDiscount, 20);
    final o = await s.placeOrder('أ', '01012345678', 'عنوان', '', 'cash');
    expect(o.pointsEarned, greaterThan(0));
  });
  test('reorder, addresses, notify, subscription, recently viewed',
      () async {
    final s = AppStore();
    s.addToCart('p1');
    final o = await s.placeOrder('أ', '01012345678', 'عنوان', '', 'cash');
    s.reorder(o);
    expect(s.cart['p1'], 1);
    s.saveAddress(const SavedAddress(id: 'a1', label: 'البيت', name: 'أ',
      phone: '01012345678', governorate: 'القاهرة', address: 'عنوان'));
    expect(s.addresses.length, 1);
    s.toggleNotify('p3');
    expect(s.notifyMe.contains('p3'), isTrue);
    s.subscribe('p2');
    expect(s.subscriptions.length, 1);
    s.cancelSubscription(s.subscriptions.first.id);
    expect(s.subscriptions.first.active, isFalse);
    s.markViewed('p4');
    expect(s.recentlyViewed.first, 'p4');
  });
  test('admin coupons, customers, csv export, chart data', () async {
    final s = AppStore();
    s.upsertCoupon('TEST20', 20);
    expect(s.applyCoupon('test20'), isTrue);
    s.addToCart('p1');
    await s.placeOrder('أ', '01012345678', 'عنوان', '', 'cash');
    expect(s.customerOrderCounts['01012345678'], 1);
    expect(s.exportOrdersCsv(), contains('01012345678'));
    expect(s.last7DaysSales.length, 7);
    expect(s.last7DaysSales.last, greaterThan(0));
  });
  testWidgets('app renders at small width without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const KafafApp());
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  });
  testWidgets('app renders at large width without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const KafafApp());
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  });
}
