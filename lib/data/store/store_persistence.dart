import 'dart:convert'; import '../models/admin_account.dart'; import '../models/admin_device.dart'; import '../models/coupon_rule.dart'; import '../models/inventory.dart';
import '../models/customer_account.dart'; import '../models/library_image.dart';
import '../models/delivery_zone.dart'; import '../models/shop_settings.dart';
import '../models/order.dart'; import '../models/product.dart';
import '../models/review.dart'; import '../models/saved_address.dart'; import '../models/subscription.dart';
import '../services/platform_service.dart'; import 'app_store.dart';
import 'store_admin_session.dart'; import 'store_sync.dart'; import 'store_stats.dart'; import 'store_inventory.dart'; 
/// Persistence only: safe load + save.
extension StorePersistence on AppStore {
  Future<void> load() async {
    final raw = await PlatformService.load(); if (raw == null || raw.isEmpty) { ensureInventory(); loaded = true; recordVisit(); refresh(); return; }
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      List<T> list<T>(String k, T Function(Map<String, dynamic>) f) =>
          ((j[k] ?? []) as List).map((e) => f(e as Map<String, dynamic>)).toList();
      imageLibrary = list('imageLibrary', LibraryImage.fromJson);
      final savedProducts = list('products', Product.fromJson);
      if (savedProducts.isNotEmpty) products = savedProducts; cart = ((j['cart'] ?? {}) as Map)
          .map((k, v) => MapEntry(k as String, (v as num).toInt()));
      favorites = ((j['favorites'] ?? []) as List).cast<String>().toSet();
      notifyMe = ((j['notifyMe'] ?? []) as List).cast<String>().toSet();
      orders = list('orders', ShopOrder.fromJson); reviews = list('reviews', Review.fromJson);
      addresses = list('addresses', SavedAddress.fromJson);
      subscriptions = list('subscriptions', Subscription.fromJson);
      customers = list('customers', CustomerAccount.fromJson);
      currentCustomerPhone = j['currentCustomerPhone'] as String?;
      notifications = ((j['notifications'] ?? []) as List).cast<String>(); recentlyViewed = ((j['recentlyViewed'] ?? []) as List).cast<String>();
      arabic = (j['arabic'] ?? true) as bool; adminPin = (j['adminPin'] ?? '1234') as String;
      ownerFailCount = (j['ownerFailCount'] ?? 0) as int;
      ownerTrustDays = (j['ownerTrustDays'] ?? 30) as int; ownerTrustEpoch = (j['ownerTrustEpoch'] ?? 0) as int;
      ownerLockedUntil = DateTime.tryParse('${j['ownerLockedUntil'] ?? ''}');
      ownerTrustedUntil = DateTime.tryParse('${j['ownerTrustedUntil'] ?? ''}');
      ownerCodeSends = ((j['ownerCodeSends'] ?? []) as List).cast<String>();
      ownerEmail = (j['ownerEmail'] ?? ownerEmail) as String; if (ownerEmail == 'activemostafa@gmail.com') ownerEmail = 'kafaf.official.food@gmail.com'; ownerSalt = (j['ownerSalt'] ?? '') as String; ownerHash = (j['ownerHash'] ?? '') as String; ownerMustChangePassword = (j['ownerMustChangePassword'] ?? true) as bool;
      adminAccounts = list('adminAccounts', AdminAccount.fromJson);
      adminDevices = list('adminDevices', AdminDevice.fromJson);
      adminInstallId = (j['adminInstallId'] ?? '') as String; currentAdminId = j['currentAdminId'] as String?;
      currentAdminDeviceId = j['currentAdminDeviceId'] as String?; ensureAdminAccounts();
      governorate = (j['governorate'] ?? governorate) as String; loyaltyPoints = (j['loyaltyPoints'] ?? 0) as int;
      fontScale = ((j['fontScale'] ?? 1) as num).toDouble(); if (j['couponsMap'] is Map) {
        couponsMap = (j['couponsMap'] as Map).map( (k, v) => MapEntry(k as String, (v as num).toDouble()));
      }
      if (j['settings'] is Map) {
        settings = ShopSettings.fromJson(j['settings'] as Map<String, dynamic>);
      }
      final savedZones = list('zones', DeliveryZone.fromJson); if (savedZones.isNotEmpty) zones = savedZones;
      selectedZoneId = (j['selectedZoneId'] ?? selectedZoneId) as String;
      adminAlerts = ((j['adminAlerts'] ?? []) as List).cast<String>(); if (j['deliveryFees'] is Map) {
        deliveryFees = (j['deliveryFees'] as Map).map( (k, v) => MapEntry(k as String, (v as num).toDouble()));
      }
      seenOnboarding = (j['seenOnboarding'] ?? (orders.isNotEmpty || customers.isNotEmpty)) as bool;
      syncQueue = ((j['syncQueue'] ?? []) as List) .map((e) => Map<String, dynamic>.from(e as Map)).toList();
      Map<String, int> ints(String k) => ((j[k] ?? {}) as Map) .map((a, b) => MapEntry('$a', (b as num).toInt()));
      weeklyVisits = ints('weeklyVisits'); productViews = ints('productViews');
      productOrders = ints('productOrders');
      catalogVersion = ((j['catalogVersion'] ?? 0) as num).toInt();
      if (j['couponRules'] is Map) {
        couponRules = (j['couponRules'] as Map).map((k, v) => MapEntry(
            '$k', CouponRule.fromJson(v as Map<String, dynamic>)));
      }
      inventory = list('inventory', InventoryRecord.fromJson);
      inventoryLog = list('inventoryLog', InventoryMovement.fromJson);
      ensureInventory();
      loaded = true; recordVisit(); refresh();
      flushSync();
    } catch (_) { loaded = true; } // bad data: keep seed, never crash
  }
  void persist() {
    try {
      PlatformService.save(jsonEncode({
        'products': products.map((e) => e.toJson()).toList(),
        'imageLibrary': imageLibrary.map((e) => e.toJson()).toList(), 'cart': cart, 'favorites': favorites.toList(),
        'notifyMe': notifyMe.toList(), 'orders': orders.map((e) => e.toJson()).toList(),
        'reviews': reviews.map((e) => e.toJson()).toList(), 'addresses': addresses.map((e) => e.toJson()).toList(),
        'subscriptions': subscriptions.map((e) => e.toJson()).toList(),
        'notifications': notifications, 'recentlyViewed': recentlyViewed, 'arabic': arabic, 'adminPin': adminPin,
        'ownerFailCount': ownerFailCount, 'ownerTrustDays': ownerTrustDays,
        'ownerTrustEpoch': ownerTrustEpoch, 'ownerCodeSends': ownerCodeSends, 'ownerEmail': ownerEmail, 'ownerSalt': ownerSalt, 'ownerHash': ownerHash, 'ownerMustChangePassword': ownerMustChangePassword,
        'ownerLockedUntil': ownerLockedUntil?.toIso8601String(),
        'ownerTrustedUntil': ownerTrustedUntil?.toIso8601String(),
        'adminAccounts': adminAccounts.map((e) => e.toJson()).toList(),
        'adminDevices': adminDevices.map((e) => e.toJson()).toList(), 'adminInstallId': adminInstallId,
        'currentAdminId': currentAdminId, 'currentAdminDeviceId': currentAdminDeviceId,
        'customers': customers.map((e) => e.toJson()).toList(), 'currentCustomerPhone': currentCustomerPhone,
        'governorate': governorate, 'loyaltyPoints': loyaltyPoints, 'fontScale': fontScale, 'couponsMap': couponsMap,
        'settings': settings.toJson(), 'zones': zones.map((e) => e.toJson()).toList(),
        'selectedZoneId': selectedZoneId, 'adminAlerts': adminAlerts,
        'deliveryFees': deliveryFees, 'seenOnboarding': seenOnboarding,
        'syncQueue': syncQueue, 'weeklyVisits': weeklyVisits,
        'productViews': productViews, 'productOrders': productOrders, 'catalogVersion': catalogVersion,
        'couponRules': couponRules.map((k, v) => MapEntry(k, v.toJson())),
        'inventory': inventory.map((e) => e.toJson()).toList(),
        'inventoryLog': inventoryLog.map((e) => e.toJson()).toList(),
      }));
    } catch (_) {}
  }
}
