import 'dart:convert';
import '../models/order.dart';
import '../models/product.dart';
import '../models/review.dart';
import '../services/platform_service.dart';
import 'app_store.dart';

extension StorePersistence on AppStore {
  Future<void> load() async {
    final raw = await PlatformService.load();
    if (raw == null || raw.isEmpty) return;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      products = (j['products'] as List)
          .map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
      cart = (j['cart'] as Map)
          .map((k, v) => MapEntry(k as String, v as int));
      favorites = (j['favorites'] as List).cast<String>().toSet();
      orders = (j['orders'] as List)
          .map((e) => ShopOrder.fromJson(e as Map<String, dynamic>)).toList();
      reviews = (j['reviews'] as List)
          .map((e) => Review.fromJson(e as Map<String, dynamic>)).toList();
      notifications = (j['notifications'] as List).cast<String>();
      arabic = (j['arabic'] ?? true) as bool;
      adminPin = (j['adminPin'] ?? '1234') as String;
      refresh();
    } catch (_) {}
  }

  void persist() {
    PlatformService.save(jsonEncode({
      'products': products.map((e) => e.toJson()).toList(),
      'cart': cart, 'favorites': favorites.toList(),
      'orders': orders.map((e) => e.toJson()).toList(),
      'reviews': reviews.map((e) => e.toJson()).toList(),
      'notifications': notifications, 'arabic': arabic,
      'adminPin': adminPin,
    }));
  }
}
