import '../models/inventory.dart';
import 'app_store.dart';
import 'store_inventory.dart';
import 'store_persistence.dart';

/// Manual out / restock / low-stock, same register.
extension StoreInventoryExtra on AppStore {
  /// Manual stock-out with a reason (damage, gift, transfer...).
  bool stockOut(String productId, double qty, {String reason = ''}) {
    if (qty <= 0) return false;
    ensureInventory();
    final r = inventoryOf(productId);
    if (r == null) return false;
    r.remaining = (r.remaining - qty).clamp(0, 999999).toDouble();
    mirrorInventory(r); moveInventory(r, 'out', -qty, reason);
    refresh(); persist(); return true;
  }
  void restockInventory(Map<String, int> items) {
    ensureInventory();
    items.forEach((id, qty) {
      final r = inventoryOf(id);
      if (r == null) return;
      r.remaining += qty;
      mirrorInventory(r); moveInventory(r, 'return', qty.toDouble());
    });
  }
  /// Products at/below the admin-set low-stock threshold (0 = off).
  List<InventoryRecord> get lowStockItems {
    final limit = settings.lowStockThreshold;
    if (limit <= 0) return [];
    ensureInventory();
    return inventory.where((r) => r.remaining <= limit).toList() ..sort((a, b) => a.remaining.compareTo(b.remaining));
  }
}
