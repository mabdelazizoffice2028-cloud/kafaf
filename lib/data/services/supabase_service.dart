import 'dart:convert';
import 'dart:io';
import '../../core/config/app_config.dart';
import '../models/order.dart';
/// Light REST sync to Supabase when configured; app works offline without it.
class SupabaseService {
  static Future<bool> pushOrder(ShopOrder o) async {
    if (!AppConfig.supabaseReady) return false;
    try {
      final client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 8);
      final req = await client.postUrl(Uri.parse(
          '${AppConfig.supabaseUrl}/rest/v1/orders'))
          .timeout(const Duration(seconds: 8));
      req.headers.set('apikey', AppConfig.supabasePublishableKey);
      req.headers.set('Authorization',
          'Bearer ${AppConfig.supabasePublishableKey}');
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode({
        'customer_name': o.name, 'phone': o.phone, 'address': o.address,
        'notes': o.notes, 'total': o.total, 'status': o.status,
        'payment_method': o.payment, 'governorate': o.governorate,
        'items': o.items.map((e) => e.toJson()).toList(),
      }));
      final res = await req.close();
      client.close();
      return res.statusCode < 300;
    } catch (_) { return false; }
  }
}
