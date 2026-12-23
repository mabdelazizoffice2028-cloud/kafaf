class OrderItem {
  final String productId, name;
  final double price;
  final int qty;
  const OrderItem(this.productId, this.name, this.price, this.qty);
  Map<String, dynamic> toJson() =>
      {'productId': productId, 'name': name, 'price': price, 'qty': qty};
  factory OrderItem.fromJson(Map<String, dynamic> j) => OrderItem(
      j['productId'] as String, j['name'] as String,
      (j['price'] as num).toDouble(), j['qty'] as int);
}
class ShopOrder {
  final String id, name, phone, address, notes, payment;
  final String governorate, gift, zoneName, deliveryType;
  final double shippingFee, discountAmount, feeMin, feeMax;
  double actualShippingFee;
  bool feeIsRange, readByAdmin, synced, stockDeducted;
  Map<String, String> statusDates;
  final int pointsEarned;
  final List<OrderItem> items;
  final double total;
  String status;
  final DateTime createdAt;
  ShopOrder({required this.id, required this.name, required this.phone,
    required this.address, this.notes = '', required this.payment,
    required this.items, required this.total, this.status = 'pending',
    required this.createdAt, this.governorate = '', this.gift = '',
    this.shippingFee = 0, this.discountAmount = 0, this.pointsEarned = 0,
    this.zoneName = '', this.deliveryType = 'delivery',
    this.feeMin = 0, this.feeMax = 0, this.feeIsRange = false,
    this.actualShippingFee = -1, this.readByAdmin = false,
    this.synced = false, this.stockDeducted = false,
    Map<String, String>? statusDates})
      : statusDates = statusDates ?? {};
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'phone': phone,
    'address': address, 'notes': notes, 'payment': payment,
    'items': items.map((e) => e.toJson()).toList(), 'total': total,
    'status': status, 'createdAt': createdAt.toIso8601String(),
    'governorate': governorate, 'gift': gift, 'shippingFee': shippingFee,
    'discountAmount': discountAmount, 'pointsEarned': pointsEarned,
    'zoneName': zoneName, 'deliveryType': deliveryType,
    'feeMin': feeMin, 'feeMax': feeMax, 'feeIsRange': feeIsRange,
    'actualShippingFee': actualShippingFee,
    'readByAdmin': readByAdmin, 'synced': synced,
    'stockDeducted': stockDeducted,
    'statusDates': statusDates};
  factory ShopOrder.fromJson(Map<String, dynamic> j) => ShopOrder(
    id: j['id'] as String, name: j['name'] as String,
    phone: j['phone'] as String, address: j['address'] as String,
    notes: (j['notes'] ?? '') as String, payment: j['payment'] as String,
    items: (j['items'] as List)
        .map((e) => OrderItem.fromJson(e as Map<String, dynamic>)).toList(),
    total: (j['total'] as num).toDouble(), status: j['status'] as String,
    createdAt: DateTime.parse(j['createdAt'] as String),
    governorate: (j['governorate'] ?? '') as String,
    gift: (j['gift'] ?? '') as String,
    shippingFee: ((j['shippingFee'] ?? 0) as num).toDouble(),
    discountAmount: ((j['discountAmount'] ?? 0) as num).toDouble(),
    pointsEarned: (j['pointsEarned'] ?? 0) as int,
    zoneName: (j['zoneName'] ?? '') as String,
    deliveryType: (j['deliveryType'] ?? 'delivery') as String,
    feeMin: ((j['feeMin'] ?? j['shippingFee'] ?? 0) as num).toDouble(),
    feeMax: ((j['feeMax'] ?? j['shippingFee'] ?? 0) as num).toDouble(),
    feeIsRange: (j['feeIsRange'] ?? false) as bool,
    actualShippingFee: ((j['actualShippingFee'] ?? -1) as num).toDouble(),
    readByAdmin: (j['readByAdmin'] ?? false) as bool,
    synced: (j['synced'] ?? false) as bool,
    stockDeducted: (j['stockDeducted'] ?? false) as bool,
    statusDates: ((j['statusDates'] ?? {}) as Map)
        .map((k, v) => MapEntry('$k', '$v')));
}
