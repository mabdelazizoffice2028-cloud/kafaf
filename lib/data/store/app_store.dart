import 'package:flutter/foundation.dart';
import '../models/category.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../models/review.dart';
import '../seed/seed_catalog.dart';
import '../services/supabase_service.dart';
import 'store_persistence.dart';

/// Single app state: catalog, cart, favorites, orders, reviews.
class AppStore extends ChangeNotifier {
  List<Product> products = List.of(seedProducts);
  final categories = seedCategories;
  Map<String, int> cart = {};
  Set<String> favorites = {};
  List<ShopOrder> orders = [];
  List<Review> reviews = [];
  List<String> notifications = [];
  bool arabic = true;
  String adminPin = '1234';
  double couponPercent = 0;
  static const coupons = {'KAFAF10': 10.0, 'WELCOME': 15.0};

  Product? byId(String id) {
    for (final p in products) { if (p.id == id) return p; }
    return null;
  }
  int get cartCount => cart.values.fold(0, (a, b) => a + b);
  double get subtotal => cart.entries.fold(0.0,
      (a, e) => a + (byId(e.key)?.price ?? 0) * e.value);
  double get discount => subtotal * couponPercent / 100;
  double get shipping =>
      subtotal == 0 || subtotal - discount >= 200 ? 0 : 50;
  double get total => subtotal - discount + shipping;

  void addToCart(String id) {
    cart[id] = (cart[id] ?? 0) + 1; notifyListeners(); persist();
  }
  void setQty(String id, int qty) {
    if (qty <= 0) { cart.remove(id); } else { cart[id] = qty; }
    notifyListeners(); persist();
  }
  void toggleFav(String id) {
    favorites.contains(id) ? favorites.remove(id) : favorites.add(id);
    notifyListeners(); persist();
  }
  bool applyCoupon(String code) {
    final v = coupons[code.trim().toUpperCase()];
    if (v == null) return false;
    couponPercent = v; notifyListeners(); persist(); return true;
  }
  Future<ShopOrder> placeOrder(String name, String phone, String address,
      String notes, String payment) async {
    final items = cart.entries.map((e) {
      final p = byId(e.key)!;
      return OrderItem(p.id, p.nameAr, p.price, e.value);
    }).toList();
    final order = ShopOrder(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name, phone: phone, address: address, notes: notes,
      payment: payment, items: items, total: total,
      createdAt: DateTime.now());
    orders.insert(0, order);
    for (final e in cart.entries) {
      final i = products.indexWhere((p) => p.id == e.key);
      if (i >= 0) {
        products[i] = products[i]
            .copyWith(stock: (products[i].stock - e.value).clamp(0, 9999));
      }
    }
    cart = {}; couponPercent = 0;
    notifications.insert(0, 'تم استلام طلبك بنجاح');
    notifyListeners(); persist();
    SupabaseService.pushOrder(order);
    return order;
  }
  void addReview(Review r) { reviews.insert(0, r); notifyListeners(); persist(); }
  void setOrderStatus(ShopOrder o, String s) {
    o.status = s;
    notifications.insert(0, 'تغيرت حالة طلبك');
    notifyListeners(); persist();
  }
  void upsertProduct(Product p) {
    final i = products.indexWhere((e) => e.id == p.id);
    if (i >= 0) { products[i] = p; } else { products.insert(0, p); }
    notifyListeners(); persist();
  }
  void toggleArabic() { arabic = !arabic; notifyListeners(); persist(); }
  void refresh() => notifyListeners();
}
