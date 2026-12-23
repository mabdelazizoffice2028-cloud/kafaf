import '../models/delivery_zone.dart';
import '../models/shop_settings.dart';
import '../services/supabase_service.dart';
import '../services/supabase_catalog.dart';
import 'store_sync.dart';
import 'app_store.dart';
import 'store_persistence.dart';

/// Owner settings logic: shop identity, zones, payments, loyalty,
/// notification toggles, editable texts, Supabase order polling.
extension StoreSettingsLogic on AppStore {
  void saveSettings(ShopSettings s) {
    settings = s; catalogVersion++;
    enqueueSync('settings', {'id': 'shop', 'data': s.toJson(),
        'catalog_version': catalogVersion});
    refresh(); persist();
  }
  bool upsertZone(DeliveryZone z) {
    if (z.name.trim().isEmpty || z.fee < 0 || z.feeMin < 0 ||
        z.feeMax < z.feeMin) return false;
    final i = zones.indexWhere((e) => e.id == z.id);
    if (i >= 0) { zones[i] = z; } else { zones.add(z); }
    refresh(); persist(); return true;
  }
  void deleteZone(String id) {
    zones.removeWhere((z) => z.id == id);
    if (selectedZoneId == id && zones.isNotEmpty) {
      selectedZoneId = zones.first.id;
    }
    refresh(); persist();
  }
  void selectZone(String id) {
    selectedZoneId = id;
    governorate = selectedZone?.name ?? governorate;
    refresh(); persist();
  }
  void deleteProduct(String id) { catalogVersion++;
    enqueueSync('product', {'id': id, 'is_active': false});
    products.removeWhere((p) => p.id == id);
    cart.remove(id); favorites.remove(id);
    refresh(); persist();
  }
  void markAdminAlertsSeen() {
    if (adminAlerts.isEmpty) return;
    adminAlerts = []; refresh(); persist();
  }
  /// Poll Supabase orders (when linked); merge new ones + alert owner.
  /// Returns count of new orders. Safe offline / unconfigured: 0.
  Future<int> pollSupabaseOrders() async {
    await flushSync();
    if (!settings.supabaseNotify) return 0;
    final remote = await SupabaseService.fetchOrders();
    var added = 0;
    for (final o in remote) {
      if (orders.any((e) => e.id == o.id)) continue;
      o.readByAdmin = false;
      orders.insert(0, o); added++;
      if (settings.notifyInApp) {
        adminAlerts.insert(0,
            '${texts.t('newOrders')}: ${o.name} ${o.total.toInt()}');
      }
    }
    if (added > 0) { refresh(); persist(); }
    return added;
  }
}

extension StoreCatalogSync on AppStore {
  /// Owner -> people: pull products/offers/settings published by the
  /// owner once Supabase is linked. Safe no-op while unconfigured.
  Future<int> pullCatalog() async {
    // Cached catalog on the phone: skip the download entirely
    // when the published version matches what we already hold.
    final remoteVersion = await SupabaseCatalog.fetchCatalogVersion();
    if (remoteVersion != null && remoteVersion == catalogVersion &&
        products.isNotEmpty) return 0;
    final rows = await SupabaseCatalog.fetchProducts();
    var changed = 0;
    for (final p in rows) {
      final i = products.indexWhere((e) => e.id == p.id);
      if (i >= 0) { products[i] = p; } else { products.insert(0, p); }
      changed++;
    }
    if (remoteVersion != null) catalogVersion = remoteVersion;
    if (changed > 0 || remoteVersion != null) { refresh(); persist(); }
    return changed;
  }
}
