import 'dart:convert';
import '../../core/config/app_config.dart';
import '../models/product.dart';
import 'supabase_service.dart';

/// Owner -> people catalog pull (products/offers). Light rows only;
/// images stay as named library references, never re-uploaded.
class SupabaseCatalog {
  /// Tiny version check: one small row. Customers download the
  /// full catalog only when the admin changed something.
  static Future<int?> fetchCatalogVersion() async {
    if (!AppConfig.supabaseReady) return null;
    try {
      final req = await SupabaseService.request('GET',
          '/rest/v1/shop_settings?select=catalog_version&id=eq.shop');
      if (req == null) return null;
      final res = await req.close();
      final body = await res.transform(utf8.decoder).join();
      if (res.statusCode >= 300) return null;
      final rows = jsonDecode(body) as List;
      if (rows.isEmpty) return null;
      return ((rows.first as Map)['catalog_version'] ?? 0) as int;
    } catch (_) { return null; }
  }
  static Future<List<Product>> fetchProducts() async {
    if (!AppConfig.supabaseReady) return [];
    try {
      final req = await SupabaseService.request('GET',
          '/rest/v1/products?select=*&order=created_at.desc&limit=500');
      if (req == null) return [];
      final res = await req.close();
      final body = await res.transform(utf8.decoder).join();
      if (res.statusCode >= 300) return [];
      return (jsonDecode(body) as List).map((r) {
        final m = r as Map<String, dynamic>;
        return Product(id: '${m['id']}',
          categoryId: '${m['category_id'] ?? ''}',
          nameAr: '${m['name_ar'] ?? ''}', nameEn: '${m['name_en'] ?? ''}',
          descAr: '${m['desc_ar'] ?? ''}', weight: '${m['weight'] ?? ''}',
          price: ((m['price'] ?? 0) as num).toDouble(),
          oldPrice: ((m['old_price'] ?? 0) as num).toDouble(),
          stock: ((m['stock'] ?? 0) as num).toInt(),
          active: m['is_active'] != false,
          featured: m['is_featured'] == true,
          batch: '${m['batch'] ?? ''}', harvest: '${m['harvest'] ?? ''}',
          image: '${m['image_url'] ?? ''}', imageId: '${m['image_id'] ?? ''}');
      }).toList();
    } catch (_) { return []; }
  }
}
