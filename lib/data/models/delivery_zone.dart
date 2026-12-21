/// A delivery area or pickup point with an owner-set fee.
/// Fee is paid by the customer on delivery (COD) unless free-shipping
/// threshold applies. Pickup = order left at a place the owner defines.
class DeliveryZone {
  final String id;
  String name, pickupPlace, note;
  double fee, feeMin, feeMax;
  bool isPickup, active;
  bool get isRange => feeMax > feeMin;
  DeliveryZone({required this.id, required this.name, this.fee = 0,
    double? feeMin, double? feeMax,
    this.isPickup = false, this.pickupPlace = '', this.note = '',
    this.active = true})
      : feeMin = feeMin ?? fee, feeMax = feeMax ?? fee;
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'fee': fee,
    'feeMin': feeMin, 'feeMax': feeMax,
    'isPickup': isPickup, 'pickupPlace': pickupPlace, 'note': note,
    'active': active};
  factory DeliveryZone.fromJson(Map<String, dynamic> j) => DeliveryZone(
    id: j['id'] as String, name: (j['name'] ?? '') as String,
    fee: ((j['fee'] ?? 0) as num).toDouble(),
    feeMin: ((j['feeMin'] ?? j['fee'] ?? 0) as num).toDouble(),
    feeMax: ((j['feeMax'] ?? j['fee'] ?? 0) as num).toDouble(),
    isPickup: (j['isPickup'] ?? false) as bool,
    pickupPlace: (j['pickupPlace'] ?? '') as String,
    note: (j['note'] ?? '') as String,
    active: (j['active'] ?? true) as bool);
}
