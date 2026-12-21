import 'package:flutter_test/flutter_test.dart';
import 'package:kafaf/data/models/delivery_zone.dart';
import 'package:kafaf/data/store/app_store.dart';
import 'package:kafaf/data/store/store_cart.dart';
import 'package:kafaf/data/store/store_orders.dart';
import 'package:kafaf/data/store/store_settings.dart';
import 'package:kafaf/data/store/store_auth.dart';

void main() {
  test('zones: Dashlut/Dayrut pickup fees admin-set, COD shipping', () {
    final s = AppStore();
    expect(s.zones.any((z) => z.id == 'dashlut'), isTrue);
    final pickup = s.zones.firstWhere((z) => z.id == 'dayrut_pickup');
    expect(pickup.isPickup, isTrue);
    s.upsertZone(DeliveryZone(id: 'dayrut_pickup', name: pickup.name,
        fee: 15, isPickup: true, pickupPlace: 'مكان في ديروط'));
    s.settings.freeShippingOver = 0; // admin can disable free shipping
    s.selectZone('dayrut_pickup');
    s.addToCart('p5'); // 100
    expect(s.shipping, 15);
    expect(s.total, 115);
    expect(s.upsertZone(DeliveryZone(id: 'x', name: '', fee: 5)),
        isFalse);
  });
  test('settings impose currency, loyalty, payments, texts', () async {
    final s = AppStore();
    s.settings.currency = 'ج.م';
    s.settings.loyaltyEarnPer = 50;
    s.settings.codEnabled = true;
    s.settings.trustText = 'ثقة معدلة';
    s.settings.whatsapp = '201017515919';
    expect(s.currency, 'ج.م');
    expect(s.settings.whatsapp, '201017515919');
    s.addToCart('p1'); // 230, free shipping over 200
    final o = await s.placeOrder('أ', '01012345678', 'دشلوط', '', 'cash');
    expect(o.pointsEarned, 4);
    expect(o.zoneName, contains('دشلوط'));
    expect(s.adminAlerts, isNotEmpty); // in-app owner alert
    s.markAdminAlertsSeen();
    expect(s.adminAlerts, isEmpty);
  });
  test('product full edit + delete by admin', () {
    final s = AppStore();
    final p = s.byId('p1')!.copyWith(price: 999, oldPrice: 1200,
        featured: false, batch: 'دفعة جديدة');
    s.upsertProduct(p);
    expect(s.byId('p1')!.price, 999);
    expect(s.byId('p1')!.oldPrice, 1200);
    s.deleteProduct('p1');
    expect(s.byId('p1'), isNull);
  });
  test('register needs address, email optional, guest orders', () async {
    final s = AppStore();
    expect(s.registerCustomer('Ahmed', '01012345678', 'secret1', 'secret1'),
        'errAddress');
    expect(s.registerCustomer('Ahmed', '01012345678', 'secret1',
        'secret1', address: 'Dashlut, Dayrut'), isNull);
    expect(s.currentCustomer!.email, isEmpty);
    final g = AppStore(); // guest: no login required to order
    g.addToCart('p5');
    final o = await g.placeOrder('Guest', '01098765432',
        'Dayrut', '', 'cash');
    expect(o.name, 'Guest');
    expect(g.isCustomerLoggedIn, isFalse);
  });
  test('supabase poll safe when unconfigured', () async {
    final s = AppStore();
    expect(await s.pollSupabaseOrders(), 0);
  });
}
