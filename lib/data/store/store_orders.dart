import '../models/order.dart';
import '../models/product.dart';
import '../models/review.dart';
import '../services/supabase_service.dart';
import 'app_store.dart';
import 'store_persistence.dart';

/// Order/review/product-admin logic only.
extension StoreOrders on AppStore {
  Future<ShopOrder> placeOrder(String name, String phone, String address,
      String notes, String payment,
      {String gift = '', String gov = ''}) async {
    if (gov.isNotEmpty) governorate = gov;
    final items = cart.entries.map((e) {
      final p = byId(e.key)!;
      return OrderItem(p.id, p.nameAr, p.price, e.value);
    }).toList();
    final earned = (total / 10).floor();
    final order = ShopOrder(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name, phone: phone, address: address, notes: notes,
      payment: payment, items: items, total: total,
      createdAt: DateTime.now(), governorate: governorate, gift: gift,
      shippingFee: shipping, discountAmount: discount,
      pointsEarned: earned);
    orders.insert(0, order);
    loyaltyPoints += earned;
    if (usePoints) loyaltyPoints -= (loyaltyPoints ~/ 100) * 100;
    for (final e in cart.entries) {
      final i = products.indexWhere((p) => p.id == e.key);
      if (i >= 0) products[i] = products[i]
          .copyWith(stock: (products[i].stock - e.value).clamp(0, 9999));
    }
    cart = {}; couponPercent = 0; bundleDiscount = 0; usePoints = false;
    notifications.insert(0, texts.t('orderReceived'));
    refresh(); persist();
    SupabaseService.pushOrder(order);
    return order;
  }
  void addReview(Review r) { reviews.insert(0, r); refresh(); persist(); }
  void setOrderStatus(ShopOrder o, String s) {
    o.status = s;
    notifications.insert(0, texts.t('statusChanged'));
    refresh(); persist();
  }
  void upsertProduct(Product p) {
    final i = products.indexWhere((e) => e.id == p.id);
    final wasOut = i >= 0 && products[i].stock <= 0;
    if (i >= 0) { products[i] = p; } else { products.insert(0, p); }
    if (wasOut && p.stock > 0 && notifyMe.contains(p.id)) {
      notifications.insert(0, '${p.nameAr} ${texts.t('backInStock')}');
      notifyMe.remove(p.id);
    }
    refresh(); persist();
  }
}
