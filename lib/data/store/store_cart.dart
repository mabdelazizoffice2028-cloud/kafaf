import '../models/bundle.dart';
import 'app_store.dart';
import 'store_persistence.dart';

/// Cart logic only.
extension StoreCart on AppStore {
  void addToCart(String id, [int qty = 1]) {
    final p = byId(id);
    if (p == null || p.stock <= 0) return;
    cart[id] = ((cart[id] ?? 0) + qty).clamp(1, p.stock);
    refresh(); persist();
  }
  void addBundle(Bundle b) {
    b.items.forEach((id, q) => addToCart(id, q));
    final separate = b.items.entries.fold(0.0,
        (a, e) => a + (byId(e.key)?.price ?? 0) * e.value);
    bundleDiscount = (separate - b.price).clamp(0, separate).toDouble();
    refresh(); persist();
  }
  void setQty(String id, int qty) {
    final p = byId(id);
    if (qty <= 0 || p == null || p.stock <= 0) { cart.remove(id); }
    else { cart[id] = qty.clamp(1, p.stock); }
    // Manual cart edits invalidate a bundle price promise.
    bundleDiscount = 0;
    if (cart.isEmpty) { couponPercent = 0; }
    refresh(); persist();
  }
  void clearCart() {
    cart = {}; bundleDiscount = 0; couponPercent = 0; appliedCoupon = '';
    refresh(); persist();
  }
  void toggleFav(String id) {
    favorites.contains(id) ? favorites.remove(id) : favorites.add(id);
    refresh(); persist();
  }
  bool applyCoupon(String code) {
    final key = code.trim().toUpperCase();
    final v = couponsMap[key];
    if (v == null) return false;
    final rule = couponRules[key];
    if (rule != null && !rule.usable) return false;
    couponPercent = v; appliedCoupon = key;
    refresh(); persist(); return true;
  }
  /// Count one real use when an order is placed with the coupon.
  void consumeCoupon() {
    if (appliedCoupon.isEmpty || couponPercent <= 0) return;
    final rule = couponRules[appliedCoupon];
    if (rule != null) rule.used++;
    appliedCoupon = '';
  }
}
