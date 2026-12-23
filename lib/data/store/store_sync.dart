import '../models/order.dart';
import '../models/product.dart';
import '../services/supabase_service.dart';
import 'app_store.dart';
import 'store_persistence.dart';

/// Light Supabase sync queue. WhatsApp order goes FIRST (checkout);
/// this queue only mirrors light text/numbers for alerts, tracking,
/// catalog/stock, customers, points and coupons. No images, video
/// or receipts. Failures stay queued and retry on next flush/load.
extension StoreSync on AppStore {
  void enqueueSync(String kind, Map<String, dynamic> payload) {
    final clean = Map<String, dynamic>.of(payload)
      ..remove('image')..remove('imageUrl')..remove('photo');
    syncQueue.removeWhere((e) => e['kind'] == kind &&
        '${(e['payload'] as Map)['id']}' == '${clean['id']}');
    syncQueue.add({'kind': kind, 'payload': clean, 'tries': 0});
    persist();
  }
  void enqueueOrder(ShopOrder o) => enqueueSync('order', {
    'id': o.id, 'customer_name': o.name, 'phone': o.phone,
    'address': o.address, 'notes': o.notes, 'total': o.total,
    'status': o.status, 'payment_method': o.payment,
    'governorate': o.governorate, 'zone_name': o.zoneName,
    'delivery_type': o.deliveryType, 'shipping_fee': o.shippingFee,
    'fee_min': o.feeMin, 'fee_max': o.feeMax,
    'actual_shipping_fee': o.actualShippingFee,
    'items': o.items.map((e) => e.toJson()).toList(),
    'created_at': o.createdAt.toIso8601String()});
  void enqueueProduct(Product p) => enqueueSync('product', {
    'id': p.id, 'name_ar': p.nameAr, 'name_en': p.nameEn,
    'price': p.price, 'old_price': p.oldPrice, 'stock': p.stock,
    'weight': p.weight, 'category_id': p.categoryId,
    'is_active': p.active, 'is_featured': p.featured,
    'desc_ar': p.descAr, 'batch': p.batch, 'harvest': p.harvest,
    'image_id': p.imageId});
  void enqueueCoupon(String code, double percent) =>
      enqueueSync('coupon', {'code': code, 'id': code,
        'discount_percent': percent, 'is_active': percent > 0});
  void enqueueCustomer() {
    final c = currentCustomer;
    if (c == null) return;
    enqueueSync('customer', {'id': c.phone, 'name': c.name,
      'phone': c.phone, 'address': c.address, 'email': c.email});
    enqueueSync('loyalty', {'id': c.phone, 'phone': c.phone,
      'points': loyaltyPoints});
  }
  /// Try queued items once; successes leave, failures stay for retry.
  Future<int> flushSync() async {
    if (syncQueue.isEmpty) return 0;
    var done = 0;
    final remain = <Map<String, dynamic>>[];
    for (final e in List.of(syncQueue)) {
      final ok = await SupabaseService.pushSync(
          e['kind'] as String,
          Map<String, dynamic>.from(e['payload'] as Map));
      if (ok) {
        done++;
        if (e['kind'] == 'order') {
          for (final o in orders) {
            if (o.id == '${(e['payload'] as Map)['id']}') o.synced = true;
          }
        }
      } else {
        e['tries'] = ((e['tries'] ?? 0) as int) + 1;
        remain.add(e);
      }
    }
    syncQueue = remain;
    refresh(); persist();
    return done;
  }
  void markOrdersRead() {
    for (final o in orders) { o.readByAdmin = true; }
    adminAlerts = [];
    refresh(); persist();
  }
  void setActualShippingFee(ShopOrder o, double fee) {
    if (fee < 0) return;
    o.actualShippingFee = fee;
    enqueueOrder(o);
    refresh(); persist();
  }
}
