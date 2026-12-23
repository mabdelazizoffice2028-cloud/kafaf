import 'dart:convert';
import 'dart:io';
import '../../core/config/app_config.dart';
import 'app_store.dart';

/// Supabase free-plan usage, estimated locally until the project is
/// linked. Estimates come from real local payload/file sizes only;
/// no server numbers are invented. After linking, official usage
/// (dashboard / Management API) replaces these estimates.
class UsageEstimate {
  final DateTime periodStart, periodEnd;
  final int dbBytes, storageBytes, queueBytes, monthOrders;
  final int imageCount, emailSendsLastHour;
  final bool linked;
  const UsageEstimate(this.periodStart, this.periodEnd, this.dbBytes,
      this.storageBytes, this.queueBytes, this.monthOrders,
      this.imageCount, this.emailSendsLastHour, this.linked);
  static const dbLimit = 500 * 1024 * 1024;
  static const storageLimit = 1024 * 1024 * 1024;
  static const egressLimit = 5 * 1024 * 1024 * 1024;
  double get dbFraction => (dbBytes / dbLimit).clamp(0, 1).toDouble();
  double get storageFraction =>
      (storageBytes / storageLimit).clamp(0, 1).toDouble();
}

extension StoreUsage on AppStore {
  UsageEstimate get usageEstimate {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month + 1, 0);
    int sizeOf(Object? v) => utf8.encode(jsonEncode(v)).length;
    final month = orders.where((o) =>
        !o.createdAt.isBefore(start) && o.createdAt.month == now.month);
    final db = sizeOf(orders.map((o) => o.toJson()).toList()) +
        sizeOf(products.map((p) => p.toJson()).toList()) +
        sizeOf(customers.map((c) => c.toJson()).toList()) +
        sizeOf(reviews.map((r) => r.toJson()).toList()) +
        sizeOf(couponsMap) + sizeOf(settings.toJson());
    var storage = 0;
    for (final img in imageLibrary) {
      try {
        final f = File(img.path);
        if (f.existsSync()) storage += f.lengthSync();
      } catch (_) { /* remote/asset path: counted as 0 locally */ }
    }
    final hourAgo = now.subtract(const Duration(hours: 1));
    final sends = ownerCodeSends.where((e) {
      final d = DateTime.tryParse(e);
      return d != null && d.isAfter(hourAgo);
    }).length;
    return UsageEstimate(start, end, db, storage, sizeOf(syncQueue),
        month.length, imageLibrary.length, sends,
        AppConfig.supabaseReady);
  }
}
