import '../models/order.dart';
import '../models/saved_address.dart';
import '../models/subscription.dart';
import 'app_store.dart';
import 'store_cart.dart';
import 'store_persistence.dart';
import 'store_stats.dart';

/// Customer feature logic: reorder, addresses, notify, subscriptions.
extension StoreFeatures on AppStore {
  void markViewed(String id) {
    if (recentlyViewed.isEmpty || recentlyViewed.first != id) {
      recordProductView(id);
    }
    recentlyViewed.remove(id);
    recentlyViewed.insert(0, id);
    if (recentlyViewed.length > 10) {
      recentlyViewed = recentlyViewed.take(10).toList();
    }
    persist();
  }
  void reorder(ShopOrder o) {
    for (final it in o.items) { addToCart(it.productId, it.qty); }
  }
  void toggleNotify(String id) {
    notifyMe.contains(id) ? notifyMe.remove(id) : notifyMe.add(id);
    refresh(); persist();
  }
  void saveAddress(SavedAddress a) {
    addresses.removeWhere((e) => e.id == a.id);
    addresses.insert(0, a);
    refresh(); persist();
  }
  void deleteAddress(String id) {
    addresses.removeWhere((e) => e.id == id);
    refresh(); persist();
  }
  void setGovernorate(String g) {
    governorate = g; refresh(); persist();
  }
  void setUsePoints(bool v) {
    usePoints = v; refresh(); persist();
  }
  void setFontScale(double v) {
    fontScale = v.clamp(0.9, 1.3).toDouble();
    refresh(); persist();
  }
  void subscribe(String productId) {
    final p = byId(productId);
    if (p == null) return;
    subscriptions.insert(0, Subscription(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      productId: p.id, productName: p.nameAr,
      nextDate: DateTime.now().add(const Duration(days: 30))));
    notifications.insert(0, texts.t('subCreated'));
    refresh(); persist();
  }
  void cancelSubscription(String id) {
    for (final s in subscriptions) {
      if (s.id == id) s.active = false;
    }
    refresh(); persist();
  }
}
