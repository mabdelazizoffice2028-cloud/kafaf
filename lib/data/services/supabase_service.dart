import 'dart:convert';
import 'dart:io';
import '../../core/config/app_config.dart';
import '../models/order.dart';
/// Light REST sync to Supabase when configured; app works offline
/// without it. Polling fetch = realtime-ready (call on admin open /
/// manual check; swap to realtime channel later without UI change).
class SupabaseService {
  static Future<HttpClientRequest?> request(String method, String path) async {
    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 8);
    final uri = Uri.parse('${AppConfig.supabaseUrl}$path');
    final req = await (method == 'POST'
        ? client.postUrl(uri) : client.getUrl(uri))
        .timeout(const Duration(seconds: 8));
    req.headers.set('apikey', AppConfig.supabasePublishableKey);
    req.headers.set('Authorization',
        'Bearer ${AppConfig.supabasePublishableKey}');
    req.headers.contentType = ContentType.json;
    return req;
  }
  static Future<bool> pushOrder(ShopOrder o) async {
    if (!AppConfig.supabaseReady) return false;
    try {
      final req = await request('POST', '/rest/v1/orders');
      if (req == null) return false;
      req.write(jsonEncode({
        'id': o.id, 'customer_name': o.name, 'phone': o.phone, 'address': o.address,
        'notes': o.notes, 'total': o.total, 'status': o.status,
        'payment_method': o.payment, 'governorate': o.governorate,
        'zone_name': o.zoneName, 'delivery_type': o.deliveryType,
        'shipping_fee': o.shippingFee, 'fee_min': o.feeMin,
        'fee_max': o.feeMax, 'actual_shipping_fee': o.actualShippingFee,
        'items': o.items.map((e) => e.toJson()).toList(),
      }));
      final res = await req.close();
      await res.drain<void>();
      return res.statusCode < 300;
    } catch (_) { return false; }
  }
  /// Light generic upsert for sync queue. Text/numbers only:
  /// no images, video or receipts ever go to Supabase (WhatsApp).
  static Future<bool> pushSync(String kind,
      Map<String, dynamic> payload) async {
    if (!AppConfig.supabaseReady) return false;
    const tables = {'order': 'orders', 'product': 'products',
      'customer': 'customers', 'coupon': 'coupons',
      'review': 'reviews', 'loyalty': 'loyalty',
      'status': 'orders', 'settings': 'shop_settings',
      'owner_security': 'owner_security', 'stats': 'shop_stats', 'inventory': 'inventory', 'product_image': 'product_images'};
    final table = tables[kind];
    if (table == null) return false;
    try {
      final req = await request('POST', '/rest/v1/$table');
      if (req == null) return false;
      req.headers.set('Prefer', 'resolution=merge-duplicates');
      req.write(jsonEncode(payload));
      final res = await req.close();
      await res.drain<void>();
      return res.statusCode < 300;
    } catch (_) { return false; }
  }
  static Future<List<ShopOrder>> fetchOrders() async {
    if (!AppConfig.supabaseReady) return [];
    try {
      final req = await request('GET',
          '/rest/v1/orders?select=*&order=created_at.desc&limit=50');
      if (req == null) return [];
      final res = await req.close();
      final body = await res.transform(utf8.decoder).join();
      if (res.statusCode >= 300) return [];
      final rows = jsonDecode(body) as List;
      return rows.map((r) => _fromRow(r as Map<String, dynamic>)).toList();
    } catch (_) { return []; }
  }
  static ShopOrder _fromRow(Map<String, dynamic> r) => ShopOrder(
    id: '${r['id'] ?? ''}', name: '${r['customer_name'] ?? ''}',
    phone: '${r['phone'] ?? ''}', address: '${r['address'] ?? ''}',
    notes: '${r['notes'] ?? ''}',
    payment: '${r['payment_method'] ?? 'cash'}',
    items: ((r['items'] ?? []) as List)
        .map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    total: ((r['total'] ?? 0) as num).toDouble(),
    status: '${r['status'] ?? 'pending'}',
    createdAt: DateTime.tryParse('${r['created_at'] ?? ''}') ??
        DateTime.now(),
    governorate: '${r['governorate'] ?? ''}',
    zoneName: '${r['zone_name'] ?? ''}',
    deliveryType: '${r['delivery_type'] ?? 'delivery'}',
    shippingFee: ((r['shipping_fee'] ?? 0) as num).toDouble(),
    feeMin: ((r['fee_min'] ?? r['shipping_fee'] ?? 0) as num).toDouble(),
    feeMax: ((r['fee_max'] ?? r['shipping_fee'] ?? 0) as num).toDouble(),
    feeIsRange: ((r['fee_max'] ?? 0) as num) >
        ((r['fee_min'] ?? 0) as num),
    actualShippingFee:
        ((r['actual_shipping_fee'] ?? -1) as num).toDouble());
}
