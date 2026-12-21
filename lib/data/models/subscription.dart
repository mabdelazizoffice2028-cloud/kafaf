class Subscription {
  final String id, productId, productName;
  final int qty, everyDays;
  final DateTime nextDate;
  bool active;
  Subscription({required this.id, required this.productId,
    required this.productName, this.qty = 1, this.everyDays = 30,
    required this.nextDate, this.active = true});
  Map<String, dynamic> toJson() => {'id': id, 'productId': productId,
    'productName': productName, 'qty': qty, 'everyDays': everyDays,
    'nextDate': nextDate.toIso8601String(), 'active': active};
  factory Subscription.fromJson(Map<String, dynamic> j) => Subscription(
    id: j['id'] as String, productId: j['productId'] as String,
    productName: (j['productName'] ?? '') as String,
    qty: (j['qty'] ?? 1) as int, everyDays: (j['everyDays'] ?? 30) as int,
    nextDate: DateTime.parse(j['nextDate'] as String),
    active: (j['active'] ?? true) as bool);
}
