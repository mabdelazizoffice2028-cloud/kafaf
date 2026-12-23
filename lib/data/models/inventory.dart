/// Independent inventory register, one row per product. The admin
/// records here only: how much he brought, how much remains with
/// him, how many units in a pack, and the unit. Product forms never
/// ask for stock; the storefront stock mirrors [remaining].
class InventoryRecord {
  final String productId;
  double broughtTotal, remaining;
  double unitsPerPack;
  String unit, packName, updatedAt;
  InventoryRecord({required this.productId, this.broughtTotal = 0,
    this.remaining = 0, this.unitsPerPack = 0, this.unit = '',
    this.packName = '', this.updatedAt = ''});
  double get packs => unitsPerPack > 0 ? remaining / unitsPerPack : 0;
  Map<String, dynamic> toJson() => {'productId': productId,
    'broughtTotal': broughtTotal, 'remaining': remaining,
    'unitsPerPack': unitsPerPack, 'unit': unit,
    'packName': packName, 'updatedAt': updatedAt};
  factory InventoryRecord.fromJson(Map<String, dynamic> j) =>
    InventoryRecord(productId: '${j['productId']}',
      broughtTotal: ((j['broughtTotal'] ?? 0) as num).toDouble(),
      remaining: ((j['remaining'] ?? 0) as num).toDouble(),
      unitsPerPack: ((j['unitsPerPack'] ?? 0) as num).toDouble(),
      unit: (j['unit'] ?? '') as String,
      packName: (j['packName'] ?? '') as String,
      updatedAt: (j['updatedAt'] ?? '') as String);
}

/// One automatic movement line in the inventory register.
class InventoryMovement {
  final String id, productId, kind, at;
  final double qty, remainingAfter;
  final String note;
  const InventoryMovement({required this.id, required this.productId,
    required this.kind, required this.qty,
    required this.remainingAfter, required this.at, this.note = ''});
  Map<String, dynamic> toJson() => {'id': id, 'productId': productId,
    'kind': kind, 'qty': qty, 'remainingAfter': remainingAfter,
    'at': at, 'note': note};
  factory InventoryMovement.fromJson(Map<String, dynamic> j) =>
    InventoryMovement(id: '${j['id']}', productId: '${j['productId']}',
      kind: '${j['kind']}', qty: ((j['qty'] ?? 0) as num).toDouble(),
      remainingAfter: ((j['remainingAfter'] ?? 0) as num).toDouble(),
      at: '${j['at'] ?? ''}', note: (j['note'] ?? '') as String);
}
