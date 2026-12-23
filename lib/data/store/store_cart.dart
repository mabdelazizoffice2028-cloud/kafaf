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
    cart = {}; bundleDiscount = 0; couponPercent = 0;
    refresh(); persist();
  }
  void toggleFav(String id) {
    favorites.contains(id) ? favorites.remove(id) : favorites.add(id);
    refresh(); persist();
  }
  bool applyCoupon(String code) {
    final v = couponsMap[code.trim().toUpperCase()];
    if (v == null) return false;
    couponPercent = v; refresh(); persist(); return true;
  }
}
