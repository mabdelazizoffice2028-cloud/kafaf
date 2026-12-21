import 'package:flutter_test/flutter_test.dart';
import 'package:kafaf/data/models/review.dart';
import 'package:kafaf/data/store/app_store.dart';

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
    s.addToCart('p5');
    expect(s.subtotal, 100);
    expect(s.shipping, 50);
    s.addToCart('p5');
    expect(s.shipping, 0);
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
}
