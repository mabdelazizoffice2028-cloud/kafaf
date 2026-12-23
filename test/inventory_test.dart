import 'package:flutter_test/flutter_test.dart';
import 'package:kafaf/data/models/product.dart';
import 'package:kafaf/data/store/app_store.dart';
import 'package:kafaf/data/store/store_cart.dart';
import 'package:kafaf/data/store/store_inventory.dart';
import 'package:kafaf/data/store/store_inventory_extra.dart';
import 'package:kafaf/data/store/store_orders.dart';

void main() {
  test('inventory is independent: brought, remaining, pack, unit', () {
    final s = AppStore();
    s.ensureInventory();
    final opening = s.inventoryOf('p1')!.remaining;
    expect(s.stockIn('p1', 24, unit: 'برطمان',
        unitsPerPack: 12, packName: 'كرتونة'), isTrue);
    final r = s.inventoryOf('p1')!;
    expect(r.remaining, opening + 24);
    expect(r.broughtTotal, opening + 24);
    expect(r.unit, 'برطمان');
    expect(r.packs, (opening + 24) / 12);
    expect(s.byId('p1')!.stock, (opening + 24).floor());
    expect(s.inventoryLog.first.kind, 'in');
  });
  test('count sets remaining with him, movement logged', () {
    final s = AppStore();
    expect(s.setRemaining('p2', 7, unit: 'عبوة'), isTrue);
    expect(s.inventoryOf('p2')!.remaining, 7);
    expect(s.byId('p2')!.stock, 7);
    expect(s.inventoryLog.first.kind, 'count');
    expect(s.setRemaining('p2', -1), isFalse);
  });
  test('stock deducts only on admin confirmation', () async {
    final s = AppStore();
    s.setRemaining('p5', 10, unit: 'عبوة');
    s.addToCart('p5', 3);
    final o = await s.placeOrder('أحمد', '0100', 'ديروط', '', 'cash');
    expect(s.inventoryOf('p5')!.remaining, 10); // pending: no deduct
    s.setOrderStatus(o, 'preparing'); // admin confirms
    expect(s.inventoryOf('p5')!.remaining, 7);
    expect(s.byId('p5')!.stock, 7);
    s.setOrderStatus(o, 'shipped'); // no double deduct
    expect(s.inventoryOf('p5')!.remaining, 7);
    s.setOrderStatus(o, 'rejected'); // restock
    expect(s.inventoryOf('p5')!.remaining, 10);
  });
  test('manual out with reason and low-stock threshold', () {
    final s = AppStore();
    s.setRemaining('p1', 5, unit: 'برطمان');
    expect(s.stockOut('p1', 2, reason: 'تلف'), isTrue);
    expect(s.inventoryOf('p1')!.remaining, 3);
    expect(s.inventoryLog.first.kind, 'out');
    expect(s.inventoryLog.first.note, 'تلف');
    expect(s.lowStockItems, isEmpty); // threshold off by default
    s.settings.lowStockThreshold = 3;
    expect(s.lowStockItems.first.productId, 'p1');
  });
  test('new product has no stock until inventory records it', () {
    final s = AppStore();
    s.upsertProduct(const Product(id: 'px', categoryId: 'tahini',
      nameAr: 'منتج جديد', nameEn: 'New', descAr: '', weight: '1 كيلو',
      price: 100, stock: 999));
    expect(s.byId('px')!.stock, 0); // form value never counts
    expect(s.inventoryOf('px')!.remaining, 0);
    s.stockIn('px', 5, unit: 'عبوة');
    expect(s.byId('px')!.stock, 5);
  });
}
// Image rules are covered in image_library_test + form validation.
