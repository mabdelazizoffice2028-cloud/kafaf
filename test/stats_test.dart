import 'package:flutter_test/flutter_test.dart';
import 'package:kafaf/data/models/review.dart';
import 'package:kafaf/data/store/app_store.dart';
import 'package:kafaf/data/store/store_admin.dart';
import 'package:kafaf/data/store/store_cart.dart';
import 'package:kafaf/data/store/store_features.dart';
import 'package:kafaf/data/store/store_orders.dart';
import 'package:kafaf/data/store/store_stats.dart';

void main() {
  test('weekly visit is one number, counted once per open', () {
    final s = AppStore();
    s.recordVisit(); s.recordVisit();
    expect(s.thisWeekVisits, 1);
    expect(s.weeklyVisits.length, 1);
  });
  test('product views and orders counters, top lists', () async {
    final s = AppStore();
    s.markViewed('p1'); s.markViewed('p1'); // rebuild guard
    s.recentlyViewed.clear(); s.markViewed('p1');
    expect(s.productViews['p1'], 2);
    s.addToCart('p1', 2);
    await s.placeOrder('أحمد', '0100', 'ديروط', '', 'cash');
    expect(s.productOrders['p1'], 2);
    expect(s.topOf(s.productOrders).first.key, 'p1');
  });
  test('coupon limits: max uses and expiry are admin-set', () async {
    final s = AppStore();
    s.upsertCoupon('ONE', 10, maxUses: 1);
    s.addToCart('p5');
    expect(s.applyCoupon('ONE'), isTrue);
    await s.placeOrder('أحمد', '0100', 'ديروط', '', 'cash');
    expect(s.couponRules['ONE']!.used, 1);
    expect(s.applyCoupon('ONE'), isFalse); // exhausted
    s.upsertCoupon('OLD', 10, expiresAt: '2020-01-01');
    expect(s.applyCoupon('OLD'), isFalse); // expired
  });
  test('review waits for admin approval', () {
    final s = AppStore();
    s.addReview(const Review('p1', 'أحمد', 5, 'ممتاز'));
    expect(s.reviews.first.approved, isFalse);
    s.approveReview(0);
    expect(s.reviews.first.approved, isTrue);
  });
  test('settings+products backup round trip, no passwords', () {
    final s = AppStore();
    s.settings.shopName = 'كفاف التجريبي';
    final backup = s.settingsBackupJson();
    expect(backup.contains('ownerHash'), isFalse);
    final s2 = AppStore();
    expect(s2.restoreSettingsBackup(backup), isTrue);
    expect(s2.settings.shopName, 'كفاف التجريبي');
    expect(s2.products.length, s.products.length);
    expect(s2.restoreSettingsBackup('junk'), isFalse);
  });
  test('catalog version bumps on admin product/settings change', () {
    final s = AppStore();
    final v = s.catalogVersion;
    s.upsertProduct(s.byId('p1')!.copyWith(price: 231));
    expect(s.catalogVersion, v + 1);
  });
}
