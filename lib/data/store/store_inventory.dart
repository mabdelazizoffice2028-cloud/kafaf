import '../models/inventory.dart';
import 'app_store.dart';
import 'store_persistence.dart';
import 'store_sync.dart';
 /// Inventory register logic only. Stock is recorded here, never in
/// the product form; product.stock is a mirror of remaining.
extension StoreInventory on AppStore {
  InventoryRecord? inventoryOf(String productId) {
    for (final r in inventory) {
      if (r.productId == productId) return r;
    }
    return null;
  }
  /// Auto-create a row per product (opening remaining = the stock
  /// already on the product, so nothing is lost in migration).
  void ensureInventory() {
    for (final p in products) {
      inventoryOf(p.id) ?? inventory.add(InventoryRecord( productId: p.id, remaining: p.stock.toDouble(),
          broughtTotal: p.stock.toDouble()));
    }
    inventory.removeWhere((r) => byId(r.productId) == null);
  }
  void mirrorInventory(InventoryRecord r) {
    final i = products.indexWhere((p) => p.id == r.productId);
    if (i >= 0) {
      products[i] = products[i].copyWith( stock: r.remaining.floor().clamp(0, 999999));
    }
    r.updatedAt = DateTime.now().toIso8601String();
    enqueueSync('inventory', {'id': r.productId, ...r.toJson()});
  }
  void moveInventory(InventoryRecord r, String kind, double qty, [String note = '']) {
    inventoryLog.insert(0, InventoryMovement( id: '${DateTime.now().microsecondsSinceEpoch}-${r.productId}',
      productId: r.productId, kind: kind, qty: qty, remainingAfter: r.remaining,
      at: DateTime.now().toIso8601String(), note: note));
    if (inventoryLog.length > 500) {
      inventoryLog = inventoryLog.take(500).toList();
    }
  }
  /// Admin brought new stock: "جاب كذا".
  bool stockIn(String productId, double qty, {String unit = '', double unitsPerPack = 0, String packName = '',
      String reason = ''}) {
    if (qty <= 0) return false;
    ensureInventory();
    final r = inventoryOf(productId);
    if (r == null) return false;
    r.broughtTotal += qty;
    r.remaining += qty;
    if (unit.trim().isNotEmpty) r.unit = unit.trim();
    if (unitsPerPack > 0) r.unitsPerPack = unitsPerPack;
    if (packName.trim().isNotEmpty) r.packName = packName.trim();
    final wasOut = r.remaining - qty <= 0;
    mirrorInventory(r); moveInventory(r, 'in', qty, reason);
    if (wasOut && notifyMe.contains(productId)) {
      notifications.insert(0, '${byId(productId)?.nameAr ?? ''} ${texts.t('backInStock')}');
      notifyMe.remove(productId);
    }
    refresh(); persist(); return true;
  }
  /// Admin counted what remains with him: "باقي عنده كذا".
  bool setRemaining(String productId, double remaining,
      {String unit = '', double unitsPerPack = 0, String packName = '', String reason = ''}) {
    if (remaining < 0) return false;
    ensureInventory();
    final r = inventoryOf(productId);
    if (r == null) return false;
    final diff = remaining - r.remaining;
    r.remaining = remaining;
    if (unit.trim().isNotEmpty) r.unit = unit.trim();
    if (unitsPerPack > 0) r.unitsPerPack = unitsPerPack;
    if (packName.trim().isNotEmpty) r.packName = packName.trim();
    mirrorInventory(r); moveInventory(r, 'count', diff, reason);
    refresh(); persist(); return true;
  }
  /// Deduction only on admin order confirmation.
  void deductInventory(Map<String, int> items) {
    ensureInventory();
    items.forEach((id, qty) {
      final r = inventoryOf(id);
      if (r == null) return;
      r.remaining = (r.remaining - qty).clamp(0, 999999).toDouble();
      mirrorInventory(r); moveInventory(r, 'sale', -qty.toDouble());
    });
  }
}
