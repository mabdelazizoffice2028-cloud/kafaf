import 'package:flutter/foundation.dart';
import '../../core/texts/app_texts.dart';
import '../models/bundle.dart';
import '../models/category.dart';
import '../models/customer_account.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../models/review.dart';
import '../models/saved_address.dart';
import '../models/subscription.dart';
import '../seed/seed_bundles.dart';
import '../seed/seed_catalog.dart';
import 'store_persistence.dart';

/// App state + cart/order logic only. No UI, colours or texts here
/// (notification wording comes from the texts layer).
class AppStore extends ChangeNotifier {
  List<Product> products = List.of(seedProducts);
  final categories = seedCategories;
  final bundles = seedBundles;
  Map<String, int> cart = {};
  Set<String> favorites = {}, notifyMe = {};
  List<ShopOrder> orders = [];
  List<Review> reviews = [];
  List<String> notifications = [], recentlyViewed = [];
  List<SavedAddress> addresses = [];
  List<Subscription> subscriptions = [];
  Map<String, double> couponsMap = {'KAFAF10': 10, 'WELCOME': 15};
  Map<String, double> deliveryFees = Map.of(seedDeliveryFees);
  String governorate = seedDeliveryFees.keys.first;
  bool arabic = true, usePoints = false;
  String adminPin = '1234';
  List<CustomerAccount> customers = [];
  String? currentCustomerPhone;
  double couponPercent = 0, bundleDiscount = 0, fontScale = 1;
  int loyaltyPoints = 0;
  Texts get texts => Texts(arabic);
  CustomerAccount? get currentCustomer {
    for (final c in customers) {
      if (c.phone == currentCustomerPhone) return c;
    }
    return null;
  }
  bool get isCustomerLoggedIn => currentCustomer != null;
  String get referralCode => 'KAFAF-FRIEND';
  Product? byId(String id) {
    for (final p in products) { if (p.id == id) return p; }
    return null;
  }
  int get cartCount => cart.values.fold(0, (a, b) => a + b);
  double get subtotal => cart.entries.fold(0.0,
      (a, e) => a + (byId(e.key)?.price ?? 0) * e.value);
  double get couponDiscount => subtotal * couponPercent / 100;
  double get pointsDiscount =>
      usePoints ? (loyaltyPoints ~/ 100) * 10.0 : 0;
  double get discount =>
      couponDiscount + bundleDiscount + pointsDiscount;
  double get deliveryFee => deliveryFees[governorate] ?? 50;
  double get shipping => subtotal == 0 ||
      subtotal - discount >= 200 ? 0 : deliveryFee;
  double get total =>
      (subtotal - discount + shipping).clamp(0, 999999).toDouble();
  double get freeShipLeft =>
      (200 - (subtotal - discount)).clamp(0, 200).toDouble();
  void addToCart(String id, [int qty = 1]) {
    final p = byId(id);
    if (p == null || p.stock <= 0) return;
    cart[id] = ((cart[id] ?? 0) + qty).clamp(1, p.stock);
    notifyListeners(); persist();
  }
  void addBundle(Bundle b) {
    b.items.forEach((id, q) => addToCart(id, q));
    final separate = b.items.entries.fold(0.0,
        (a, e) => a + (byId(e.key)?.price ?? 0) * e.value);
    bundleDiscount = (separate - b.price).clamp(0, separate).toDouble();
    notifyListeners(); persist();
  }
  void setQty(String id, int qty) {
    if (qty <= 0) { cart.remove(id); } else { cart[id] = qty; }
    if (cart.isEmpty) { bundleDiscount = 0; couponPercent = 0; }
    notifyListeners(); persist();
  }
  void toggleFav(String id) {
    favorites.contains(id) ? favorites.remove(id) : favorites.add(id);
    notifyListeners(); persist();
  }
  bool applyCoupon(String code) {
    final v = couponsMap[code.trim().toUpperCase()];
    if (v == null) return false;
    couponPercent = v; notifyListeners(); persist(); return true;
  }
  void toggleArabic() { arabic = !arabic; notifyListeners(); persist(); }
  void refresh() => notifyListeners();
}
