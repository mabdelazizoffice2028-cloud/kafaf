import '../models/order.dart';
import '../models/product.dart';
import '../models/review.dart';
import 'store_sync.dart';
import 'app_store.dart';
import 'store_persistence.dart';
import 'store_stats.dart';
import 'store_cart.dart';
import 'store_inventory.dart';
import 'store_inventory_extra.dart';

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
    final earned = settings.loyaltyEarnPer > 0
        ? (total / settings.loyaltyEarnPer).floor() : 0;
    final order = ShopOrder(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name, phone: phone, address: address, notes: notes,
      payment: payment, items: items, total: total,
      createdAt: DateTime.now(), governorate: governorate, gift: gift,
      shippingFee: shipping, discountAmount: discount,
      feeMin: shipping == 0 ? 0 : (selectedZone?.feeMin ?? shipping),
      feeMax: shipping == 0 ? 0 : (selectedZone?.feeMax ?? shipping),
      feeIsRange: shipping > 0 && (selectedZone?.isRange ?? false),
      statusDates: {'pending': DateTime.now().toIso8601String()},
      pointsEarned: earned, zoneName: selectedZone?.name ?? governorate,
      deliveryType: (selectedZone?.isPickup ?? false) ? 'pickup' : 'delivery');
    orders.insert(0, order);
    loyaltyPoints += earned;
    if (usePoints && settings.loyaltyRedeemPoints > 0) {
      loyaltyPoints -= (loyaltyPoints ~/ settings.loyaltyRedeemPoints) *
          settings.loyaltyRedeemPoints;
    }
    // Stock does NOT deduct yet: only when the admin confirms
    // the order (preparing/shipped/delivered) in setOrderStatus.
    recordProductOrders({for (final e in order.items) e.productId: e.qty});
    consumeCoupon();
    cart = {}; couponPercent = 0; bundleDiscount = 0; usePoints = false;
    notifications.insert(0, texts.t('orderReceived'));
    if (settings.notifyInApp) {
      adminAlerts.insert(0,
          '${texts.t('newOrders')}: $name ${total.toInt()}');
    }
    enqueueOrder(order); enqueueCustomer();
    refresh(); persist();
    return order;
  }
  void addReview(Review r) {
    reviews.insert(0, r);
    enqueueSync('review', {'id': '${r.productId}-${r.name}',
      'product_id': r.productId, 'customer_name': r.name,
      'rating': r.stars, 'comment': r.comment, 'approved': false});
    refresh(); persist();
  }
  void setOrderStatus(ShopOrder o, String s) {
    const confirmed = {'preparing', 'shipped', 'delivered'};
    if (confirmed.contains(s) && !o.stockDeducted) {
      deductInventory({for (final i in o.items) i.productId: i.qty});
      o.stockDeducted = true;
    }
    if (s == 'rejected' && o.stockDeducted) {
      restockInventory({for (final i in o.items) i.productId: i.qty});
      o.stockDeducted = false;
    }
    o.status = s;
    o.statusDates[s] = DateTime.now().toIso8601String();
    enqueueOrder(o);
    notifications.insert(0, texts.t('statusChanged'));
    refresh(); persist();
  }
  void upsertProduct(Product p) { catalogVersion++;
    final i = products.indexWhere((e) => e.id == p.id);
    final kept = i >= 0 ? products[i].stock : 0;
    final saved = p.copyWith(stock: kept);
    if (i >= 0) { products[i] = saved; } else { products.insert(0, saved); }
    ensureInventory();
    enqueueProduct(p);
    refresh(); persist();
  }
}
