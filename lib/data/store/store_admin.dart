import 'app_store.dart';
import 'store_persistence.dart';
import 'store_sync.dart';
import '../models/coupon_rule.dart';
import 'store_stats.dart';

/// Owner logic: coupons, delivery fees, customers, export, charts data.
extension StoreAdmin on AppStore {
  void upsertCoupon(String code, double percent,
      {int maxUses = 0, String expiresAt = ''}) {
    if (code.trim().isEmpty || percent <= 0 || percent > 90) return;
    final key = code.trim().toUpperCase();
    couponsMap[key] = percent;
    final old = couponRules[key];
    couponRules[key] = CouponRule(maxUses: maxUses < 0 ? 0 : maxUses,
        used: old?.used ?? 0, expiresAt: expiresAt.trim());
    enqueueCoupon(key, percent);
    refresh(); persist();
  }
  void deleteCoupon(String code) {
    couponsMap.remove(code); couponRules.remove(code);
    enqueueCoupon(code, 0);
    refresh(); persist();
  }
  void setDeliveryFee(String gov, double fee) {
    if (fee < 0) return;
    deliveryFees[gov] = fee;
    refresh(); persist();
  }
  Map<String, int> get customerOrderCounts {
    final m = <String, int>{};
    for (final o in orders) { m[o.phone] = (m[o.phone] ?? 0) + 1; }
    return m;
  }
  List<double> get last7DaysSales {
    final now = DateTime.now();
    return List.generate(7, (i) {
      final day = DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: 6 - i));
      return orders.where((o) =>
          o.createdAt.year == day.year &&
          o.createdAt.month == day.month &&
          o.createdAt.day == day.day)
          .fold(0.0, (a, o) => a + o.total);
    });
  }
  List<dynamic> get _monthOrders { final n = DateTime.now();
    return orders.where((o) => o.createdAt.month == n.month &&
      o.createdAt.year == n.year && o.status != 'rejected').toList(); }
  double get monthSales => _monthOrders.fold(0.0, (a, o) => a + o.total);
  int get monthOrderCount => _monthOrders.length;
  double get monthIncome => _monthOrders
      .where((o) => o.status == 'delivered')
      .fold(0.0, (a, o) => a + o.total);
  int get monthDelivered =>
      _monthOrders.where((o) => o.status == 'delivered').length;
  double get monthAvgOrder =>
      monthOrderCount == 0 ? 0 : monthSales / monthOrderCount;
  double get todaySales { final n = DateTime.now();
    return orders.where((o) => o.status != 'rejected' &&
      o.createdAt.day == n.day && o.createdAt.month == n.month &&
      o.createdAt.year == n.year).fold(0.0, (a, o) => a + o.total); }
  int get todayOrderCount { final n = DateTime.now();
    return orders.where((o) => o.status != 'rejected' &&
      o.createdAt.day == n.day && o.createdAt.month == n.month &&
      o.createdAt.year == n.year).length; }
  String exportOrdersCsv() {
    final b = StringBuffer(
        'id,date,name,phone,governorate,address,total,status,payment\n');
    for (final o in orders) {
      String q(String v) => '"${v.replaceAll('"', '""')}"';
      b.writeln([o.id, o.createdAt.toIso8601String(), q(o.name),
        o.phone, q(o.governorate), q(o.address), o.total.toInt(),
        o.status, o.payment].join(','));
    }
    return b.toString();
  }
  String backupJson() => settingsBackupJson();
}
