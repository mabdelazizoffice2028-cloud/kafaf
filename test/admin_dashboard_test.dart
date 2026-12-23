import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kafaf/data/models/order.dart';
import 'package:kafaf/data/store/app_store.dart';
import 'package:kafaf/data/store/store_admin.dart';
import 'package:kafaf/data/store/store_owner_auth.dart';
import 'package:kafaf/data/store/store_sync.dart';
import 'package:kafaf/features/account/auth_screen.dart';
import 'package:kafaf/features/admin/admin_report.dart';

ShopOrder o(String id, double total, String status) => ShopOrder(
  id: id, name: 'A', phone: '01012345678', address: 'Dashlut',
  payment: 'whatsapp_cod', total: total, status: status,
  createdAt: DateTime.now(),
  items: [OrderItem('p1', 'Honey', total, 1)]);

void main() {
  test('month account: sales, income, orders, average', () {
    final s = AppStore();
    s.orders = [o('1', 200, 'delivered'), o('2', 100, 'pending'),
      o('3', 999, 'rejected')];
    expect(s.monthSales, 300);
    expect(s.monthIncome, 200);
    expect(s.monthOrderCount, 2);
    expect(s.monthDelivered, 1);
    expect(s.monthAvgOrder, 150);
  });
  test('owner lockout after 5 wrong PINs, trust and revoke', () {
    final s = AppStore();
    for (var i = 0; i < 5; i++) { expect(s.checkOwnerPin('9999'), isFalse); }
    expect(s.ownerLocked, isTrue);
    expect(s.checkOwnerPin('12345678'), isFalse);
    s.ownerLockedUntil = null;
    expect(s.checkOwnerPin('12345678'), isTrue);
    s.setOwnerTrustDays(7); s.trustOwnerDevice();
    expect(s.ownerDeviceTrusted, isTrue);
    s.revokeOwnerTrust();
    expect(s.ownerDeviceTrusted, isFalse);
    expect(s.ownerTrustEpoch, 1);
    expect(s.syncQueue.any((e) => e['kind'] == 'owner_security'), isTrue);
  });
  test('email code rate limit: max 2 per hour', () {
    final s = AppStore();
    s.ownerCodeSends = [DateTime.now().toIso8601String(),
      DateTime.now().toIso8601String()];
    expect(s.canSendOwnerCode, isFalse);
    s.ownerCodeSends = [DateTime.now()
        .subtract(const Duration(hours: 2)).toIso8601String()];
    expect(s.canSendOwnerCode, isTrue);
  });
  test('product/settings sync queued light, no image payload', () {
    final s = AppStore();
    s.enqueueProduct(s.products.first);
    final e = s.syncQueue.last;
    expect(e['kind'], 'product');
    expect((e['payload'] as Map).containsKey('image'), isFalse);
    expect((e['payload'] as Map)['image_id'], isNotNull);
  });
  test('unified login: owner email vs customer, hashed password', () {
    final s = AppStore();
    expect(s.ownerMustChangePassword, isTrue);
    expect(s.loginUnified('kafaf.official.food@gmail.com', '12345678'), 'owner');
    expect(s.ownerHash, isNot(contains('12345678')));
    expect(s.loginUnified('01012345678', 'x'), 'customer');
    expect(s.loginUnified('kafaf.official.food@gmail.com', 'wrong'),
        'errBadLogin');
    expect(s.changeOwnerPassword('12345678', 'weak'), 'errStrongPassword');
    expect(s.changeOwnerPassword('12345678', 'secret99'), isNull);
    expect(s.ownerMustChangePassword, isFalse);
    expect(s.loginUnified('kafaf.official.food@gmail.com', '12345678'), 'errBadLogin');
    expect(s.loginUnified('kafaf.official.food@gmail.com', 'secret99'), 'owner');
    expect(s.changeOwnerEmail('secret99', 'new@mail.com'), isNull);
    expect(s.loginUnified('new@mail.com', 'secret99'), 'owner');
  });
  testWidgets('normal login screen has no owner label', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final s = AppStore();
    await tester.pumpWidget(MaterialApp(home: AuthScreen(s)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('دخول صاحب المتجر'), findsNothing);
    expect(find.text('رقم الموبايل أو الإيميل'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first,
        'kafaf.official.food@gmail.com');
    await tester.enterText(find.byType(TextField).last, '12345678');
    await tester.tap(find.widgetWithText(ElevatedButton, 'تسجيل الدخول'));
    await tester.pumpAndSettle();
    expect(find.text('غيّر كلمة السر المؤقتة دلوقتي'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
  testWidgets('admin report renders KPIs small width', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final s = AppStore();
    s.orders = [o('1', 200, 'delivered')];
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: AdminReport(s))));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('حساب الشهر'), findsOneWidget);
    expect(find.textContaining('200'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
