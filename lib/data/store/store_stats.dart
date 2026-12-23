import 'dart:convert';
import '../models/product.dart';
import '../models/shop_settings.dart';
import 'app_store.dart';
import 'store_persistence.dart';
import 'store_sync.dart';

/// Light stats + backup. Counters are single numbers (one per week,
/// one per product), coalesced in the sync queue, so the free tier
/// sees tiny rows only. No person tracking.
extension StoreStats on AppStore {
  static String weekKey([DateTime? d]) {
    final n = d ?? DateTime.now();
    final monday = DateTime(n.year, n.month, n.day)
        .subtract(Duration(days: n.weekday - 1));
    return '${monday.year}-${monday.month.toString().padLeft(2, '0')}'
        '-${monday.day.toString().padLeft(2, '0')}';
  }
  int get thisWeekVisits => weeklyVisits[weekKey()] ?? 0;
  double get weekSales => last7Total;
  double get last7Total {
    final from = DateTime.now().subtract(const Duration(days: 7));
    return orders.where((o) => o.status != 'rejected' &&
        o.createdAt.isAfter(from)).fold(0.0, (a, o) => a + o.total);
  }
  /// Once per app open: bump this week's single number.
  void recordVisit() {
    if (visitCounted) return;
    visitCounted = true;
    final k = weekKey();
    weeklyVisits[k] = (weeklyVisits[k] ?? 0) + 1;
    if (weeklyVisits.length > 12) {
      final keys = weeklyVisits.keys.toList()..sort();
      for (final old in keys.take(weeklyVisits.length - 12)) {
        weeklyVisits.remove(old);
      }
    }
    enqueueSync('stats', {'id': 'visits-$k', 'week': k,
      'visits': weeklyVisits[k]});
    persist();
  }
  void recordProductView(String id) {
    productViews[id] = (productViews[id] ?? 0) + 1;
    enqueueSync('stats', {'id': 'views-$id', 'product_id': id,
      'views': productViews[id]});
    persist();
  }
  void recordProductOrders(Map<String, int> items) {
    items.forEach((id, qty) {
      productOrders[id] = (productOrders[id] ?? 0) + qty;
      enqueueSync('stats', {'id': 'orders-$id', 'product_id': id,
        'orders': productOrders[id]});
    });
  }
  List<MapEntry<String, int>> topOf(Map<String, int> m, [int n = 5]) =>
      (m.entries.toList()..sort((a, b) => b.value.compareTo(a.value)))
          .take(n).toList();
  String productName(String id) => byId(id)?.name(arabic) ?? id;
  /// Real backup: settings + products + zones + coupons, as JSON
  /// the admin copies anywhere. No passwords, no customer data.
  String settingsBackupJson() => jsonEncode({
    'kafafBackup': 1, 'catalogVersion': catalogVersion,
    'settings': settings.toJson(),
    'products': products.map((e) => e.toJson()).toList(),
    'zones': zones.map((e) => e.toJson()).toList(),
    'couponsMap': couponsMap,
    'couponRules': couponRules.map((k, v) => MapEntry(k, v.toJson())),
  });
  bool restoreSettingsBackup(String raw) {
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      if (j['kafafBackup'] != 1) return false;
      settings = ShopSettings.fromJson(
          j['settings'] as Map<String, dynamic>);
      final ps = ((j['products'] ?? []) as List)
          .map((e) => Product.fromJson(e as Map<String, dynamic>))
          .toList();
      if (ps.isNotEmpty) products = ps;
      couponsMap = ((j['couponsMap'] ?? {}) as Map)
          .map((k, v) => MapEntry('$k', (v as num).toDouble()));
      catalogVersion++;
      refresh(); persist(); return true;
    } catch (_) { return false; }
  }
  void approveReview(int index) {
    if (index < 0 || index >= reviews.length) return;
    reviews[index] = reviews[index].copyWith(approved: true);
    enqueueSync('review', {'id': reviews[index].id,
      'product_id': reviews[index].productId,
      'customer_name': reviews[index].name,
      'rating': reviews[index].stars,
      'comment': reviews[index].comment, 'approved': true});
    refresh(); persist();
  }
  void deleteReview(int index) {
    if (index < 0 || index >= reviews.length) return;
    reviews.removeAt(index); refresh(); persist();
  }
}
