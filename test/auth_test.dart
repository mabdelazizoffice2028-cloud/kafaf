import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kafaf/data/services/password_hasher.dart';
import 'package:kafaf/data/store/app_store.dart';
import 'package:kafaf/data/store/store_auth.dart';
import 'package:kafaf/features/account/account_screen.dart';

void main() {
  test('sha256 known vector', () {
    expect(PasswordHasher.sha256Hex(utf8.encode('abc')),
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad');
  });
  test('customer register, duplicate, login, logout', () {
    final s = AppStore();
    expect(s.isCustomerLoggedIn, isFalse);
    expect(s.registerCustomer('Ahmed', '01012345678',
        'secret1', 'secret1', address: 'Dashlut, Dayrut'), isNull);
    expect(s.isCustomerLoggedIn, isTrue);
    expect(s.currentCustomer!.name, 'Ahmed');
    // Password never stored in plain text.
    expect(s.customers.single.passwordHash, isNot(contains('secret1')));
    s.logoutCustomer();
    expect(s.isCustomerLoggedIn, isFalse);
    expect(s.registerCustomer('Ahmed', '01012345678',
        'secret1', 'secret1', address: 'Dashlut, Dayrut'), 'errPhoneTaken');
    expect(s.loginCustomer('01012345678', 'wrong-pass'), 'errBadLogin');
    expect(s.loginCustomer('01012345678', 'secret1'), isNull);
    expect(s.isCustomerLoggedIn, isTrue);
  });
  test('register validation errors in Arabic keys', () {
    final s = AppStore();
    expect(s.registerCustomer('', '01012345678', 'secret1', 'secret1', address: 'Dashlut, Dayrut'),
        'errName');
    expect(s.registerCustomer('Ahmed', '123', 'secret1', 'secret1', address: 'Dashlut, Dayrut'),
        'errPhone');
    expect(s.registerCustomer('Ahmed', '01012345678', '123', '123', address: 'Dashlut, Dayrut'),
        'errPasswordShort');
    expect(s.registerCustomer('Ahmed', '01012345678',
        'secret1', 'secret2', address: 'Dashlut, Dayrut'), 'errPasswordMatch');
    expect(s.customers, isEmpty);
  });
  test('owner PIN separate from customer account', () {
    final s = AppStore();
    s.registerCustomer('Ahmed', '01012345678', 'secret1', 'secret1', address: 'Dashlut, Dayrut');
    expect(s.adminPin, '1234');
    s.logoutCustomer();
    expect(s.adminPin, '1234');
  });
  testWidgets('account tab guest vs owner entry, small width',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final s = AppStore();
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: AccountScreen(s))));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('تسجيل الدخول'), findsWidgets);
    expect(find.text('إنشاء حساب جديد'), findsWidgets);
    await tester.scrollUntilVisible(
        find.text('دخول صاحب المتجر'), 200);
    expect(find.text('دخول صاحب المتجر'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
