/// Admin-set coupon limits. Zero maxUses = admin chose unlimited;
/// empty expiresAt = admin chose no expiry. Nothing is invented.
class CouponRule {
  int maxUses, used;
  String expiresAt;
  CouponRule({this.maxUses = 0, this.used = 0, this.expiresAt = ''});
  bool get expired {
    final d = DateTime.tryParse(expiresAt);
    return d != null && DateTime.now().isAfter(
        DateTime(d.year, d.month, d.day, 23, 59, 59));
  }
  bool get exhausted => maxUses > 0 && used >= maxUses;
  bool get usable => !expired && !exhausted;
  Map<String, dynamic> toJson() => {'maxUses': maxUses,
    'used': used, 'expiresAt': expiresAt};
  factory CouponRule.fromJson(Map<String, dynamic> j) => CouponRule(
    maxUses: ((j['maxUses'] ?? 0) as num).toInt(),
    used: ((j['used'] ?? 0) as num).toInt(),
    expiresAt: (j['expiresAt'] ?? '') as String);
}
