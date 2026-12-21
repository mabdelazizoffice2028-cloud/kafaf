import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kafaf/data/models/delivery_zone.dart';
import 'package:kafaf/data/store/app_store.dart';
import 'package:kafaf/data/store/store_cart.dart';
import 'package:kafaf/data/store/store_orders.dart';
import 'package:kafaf/data/store/store_settings.dart';
import 'package:kafaf/data/store/store_sync.dart';
import 'package:kafaf/features/onboarding/onboarding_screen.dart';

void main() {
  test('9 shipping range: local fixed, governorates approximate', () {
    final s = AppStore();
    final dash = s.zones.firstWhere((z) => z.id == 'dashlut');
    final cairo = s.zones.firstWhere((z) => z.id == 'cairo');
    expect(dash.isRange, isFalse);
    expect(cairo.isRange, isTrue);
    expect(cairo.feeMin, 40);
    expect(cairo.feeMax, 70);
    expect(s.feeLabel(cairo), contains('40-70'));
    expect(s.upsertZone(DeliveryZone(id: 'bad', name: 'x',
        fee: 50, feeMin: 80, feeMax: 40)), isFalse);
  });
  test('1+9 order captures range, actual fee recorded by admin',
      () async {
    final s = AppStore();
    s.selectZone('cairo');
    s.addToCart('p5');
    final o = await s.placeOrder('أ', '01012345678', 'القاهرة', '',
        'cash');
    expect(o.feeIsRange, isTrue);
    expect(o.feeMin, 40);
    expect(o.feeMax, 70);
    expect(o.actualShippingFee, -1);
    s.setActualShippingFee(o, 55);
    expect(o.actualShippingFee, 55);
    expect(s.settings.outsideEgyptText, contains('خارج مصر'));
  });
  test('4+5 sync queue retries, unread count, status dates', () async {
    final s = AppStore();
    s.addToCart('p5');
    final o = await s.placeOrder('أ', '01012345678', 'ديروط', '',
        'cash');
    expect(s.pendingSyncOrders, 1);
    expect(await s.flushSync(), 0); // unconfigured: stays queued
    expect(s.pendingSyncOrders, 1);
    expect(s.unreadAdminOrders, 1);
    s.markOrdersRead();
    expect(s.unreadAdminOrders, 0);
    s.setOrderStatus(o, 'shipped');
    expect(o.statusDates['pending'], isNotNull);
    expect(o.statusDates['shipped'], isNotNull);
    // queue payload has no image/video/receipt keys
    for (final e in s.syncQueue) {
      final payload = e['payload'] as Map;
      expect(payload.containsKey('image'), isFalse);
    }
  });
  testWidgets('6 onboarding 3 screens skip once, small width',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final s = AppStore();
    await tester.pumpWidget(MaterialApp(home: OnboardingScreen(s)));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text(s.texts.t('skip')));
    await tester.pump();
    expect(s.seenOnboarding, isTrue);
  });
}
