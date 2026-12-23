import 'package:flutter/foundation.dart'; import '../../core/texts/app_texts.dart';
import '../models/category.dart'; import '../models/admin_account.dart';
import '../models/coupon_rule.dart'; import '../models/inventory.dart'; import '../models/admin_device.dart';
import '../models/customer_account.dart'; import '../models/library_image.dart';
import '../models/delivery_zone.dart'; import '../models/shop_settings.dart';
import '../models/order.dart'; import '../models/product.dart';
import '../models/review.dart'; import '../models/saved_address.dart';
import '../models/subscription.dart'; import '../seed/seed_bundles.dart';
import '../seed/seed_catalog.dart'; import '../seed/seed_settings.dart';
import 'store_persistence.dart';
 /// App state + cart/order logic only. No UI, colours or texts here
/// (notification wording comes from the texts layer).
class AppStore extends ChangeNotifier {
  List<Product> products = List.of(seedProducts);
  final categories = seedCategories; final bundles = seedBundles;
  Map<String, int> cart = {};
  Set<String> favorites = {}, notifyMe = {};
  List<ShopOrder> orders = [];
  List<Review> reviews = [];
  List<String> notifications = [], recentlyViewed = [];
  List<SavedAddress> addresses = [];
  List<Subscription> subscriptions = [];
  Map<String, double> couponsMap = {}; // admin creates coupons; none invented
  Map<String, CouponRule> couponRules = {}; String appliedCoupon = '';
  ShopSettings settings = seedSettings();
  List<DeliveryZone> zones = seedZones();
  String selectedZoneId = 'dashlut'; List<String> adminAlerts = [];
  String governorate = '';
  Map<String, double> deliveryFees = Map.of(seedDeliveryFees);
  bool arabic = true, usePoints = false;
  bool seenOnboarding = false, loaded = false;
  List<Map<String, dynamic>> syncQueue = [];
  String adminPin = '1234';
  int ownerFailCount = 0, ownerTrustDays = 30, ownerTrustEpoch = 0;
  DateTime? ownerLockedUntil, ownerTrustedUntil;
  List<String> ownerCodeSends = [];
  String ownerEmail = 'kafaf.official.food@gmail.com', ownerSalt = '', ownerHash = '';
  bool ownerMustChangePassword = true;
  List<AdminAccount> adminAccounts = []; List<AdminDevice> adminDevices = [];
  String adminInstallId = '';
  String? currentAdminId, currentAdminDeviceId;
  List<CustomerAccount> customers = []; List<LibraryImage> imageLibrary = [];
  String? currentCustomerPhone;
  double couponPercent = 0, bundleDiscount = 0, fontScale = 1;
  int loyaltyPoints = 0;
  // Light counters (one number each) + cached-catalog version.
  Map<String, int> weeklyVisits = {}, productViews = {}, productOrders = {};
  int catalogVersion = 0;
  bool visitCounted = false;
  List<InventoryRecord> inventory = [];
  List<InventoryMovement> inventoryLog = [];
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
    for (final p in products) { if (p.id == id) return p; } return null; }
 int get cartCount => cart.values.fold(0, (a, b) => a + b);
  double get subtotal => cart.entries.fold(0.0, (a, e) => a + (byId(e.key)?.price ?? 0) * e.value);
  double get couponDiscount => subtotal * couponPercent / 100;
  String get currency => settings.currency;
  DeliveryZone? get selectedZone {
    for (final z in zones) {
      if (z.id == selectedZoneId && z.active) return z;
    }
    for (final z in zones) {
      if (z.active) return z;
    }
    return null;
  }
 List<DeliveryZone> get activeZones => zones.where((z) => z.active).toList();
  double get pointsDiscount => usePoints && settings.loyaltyRedeemPoints > 0
      ? (loyaltyPoints ~/ settings.loyaltyRedeemPoints) * settings.loyaltyRedeemValue : 0;
  double get discount => (couponDiscount + bundleDiscount + pointsDiscount) .clamp(0, subtotal) .toDouble();
  double get deliveryFee => selectedZone?.fee ?? 0;
  double get shipping => subtotal == 0 || (settings.freeShippingOver > 0 &&
              subtotal - discount >= settings.freeShippingOver) ? 0 : deliveryFee;
  double get total => (subtotal - discount + shipping).clamp(0, 999999).toDouble();
  double get freeShipLeft => settings.freeShippingOver <= 0 ? 0 : (settings.freeShippingOver - (subtotal - discount))
            .clamp(0, settings.freeShippingOver) .toDouble();
  int get unreadAdminOrders => orders.where((o) => !o.readByAdmin).length;
  int get pendingSyncOrders => syncQueue.where((e) => e['kind'] == 'order').length;
  String feeLabel(DeliveryZone z) => z.isRange ? '${z.feeMin.toInt()}-${z.feeMax.toInt()} $currency '
            '(${texts.t('feeApprox')})' : '${z.fee.toInt()} $currency (${texts.t('feeFixed')})';
  String get shippingLabel {
    final z = selectedZone;
    if (shipping == 0) return texts.t('free');
    return z == null ? '$shipping' : feeLabel(z);
  }
  void toggleArabic() { arabic = !arabic; notifyListeners(); persist(); }
 void refresh() => notifyListeners();
}
