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
  final List<OrderItem> items;
  final double total;
  String status;
  final DateTime createdAt;
  ShopOrder({required this.id, required this.name, required this.phone,
    required this.address, this.notes = '', required this.payment,
    required this.items, required this.total, this.status = 'pending',
    required this.createdAt});
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'phone': phone,
    'address': address, 'notes': notes, 'payment': payment,
    'items': items.map((e) => e.toJson()).toList(), 'total': total,
    'status': status, 'createdAt': createdAt.toIso8601String()};
  factory ShopOrder.fromJson(Map<String, dynamic> j) => ShopOrder(
    id: j['id'] as String, name: j['name'] as String,
    phone: j['phone'] as String, address: j['address'] as String,
    notes: (j['notes'] ?? '') as String, payment: j['payment'] as String,
    items: (j['items'] as List)
        .map((e) => OrderItem.fromJson(e as Map<String, dynamic>)).toList(),
    total: (j['total'] as num).toDouble(), status: j['status'] as String,
    createdAt: DateTime.parse(j['createdAt'] as String));
}
