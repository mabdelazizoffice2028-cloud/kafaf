import 'package:flutter_test/flutter_test.dart';
import 'package:kafaf/data/models/admin_account.dart';
import 'package:kafaf/data/store/app_store.dart';
import 'package:kafaf/data/store/store_admin_accounts.dart';
import 'package:kafaf/data/store/store_admin_crud.dart';
import 'package:kafaf/data/store/store_admin_devices.dart';
import 'package:kafaf/data/store/store_admin_session.dart';
import 'package:kafaf/data/store/store_owner_auth.dart';

void main() {
  AppStore owner() {
    final s = AppStore();
    expect(s.loginUnified('kafaf.official.food@gmail.com',
        '12345678'), 'owner');
    expect(s.adminSessionValid, isTrue);
    return s;
  }
  test('multi-admin permissions and remembered device', () {
    final s = owner();
    // Sensitive action blocked without email confirmation.
    expect(s.addAdmin(name: 'A', email: 'a@mail.com',
        tempPassword: 'temp1234',
        permissions: {AdminPermissions.products},
        emailConfirmed: false), 'errEmailConfirmRequired');
    expect(s.adminAccounts.length, 1);
    expect(s.addAdmin(name: 'A', email: 'a@mail.com',
        tempPassword: 'temp1234',
        permissions: {AdminPermissions.products},
        emailConfirmed: true), isNull);
    s.logoutAdmin();
    expect(s.adminSessionValid, isFalse);
    expect(s.loginUnified('a@mail.com', 'temp1234'), 'admin');
    expect(s.adminSessionValid, isTrue);
    expect(s.adminCan(AdminPermissions.products), isTrue);
    expect(s.adminCan(AdminPermissions.settings), isFalse);
    expect(s.currentAdmin!.mustChangePassword, isTrue);
    expect(s.changeOwnerPassword('temp1234', 'secret99'), isNull);
    expect(s.currentAdmin!.mustChangePassword, isFalse);
  });
  test('device logout block delete require confirmation', () {
    final s = owner();
    final deviceId = s.currentAdminDeviceId!;
    expect(s.manageAdminDevice(deviceId, 'block',
        emailConfirmed: false), 'errEmailConfirmRequired');
    expect(s.adminSessionValid, isTrue);
    expect(s.manageAdminDevice(deviceId, 'logout',
        emailConfirmed: true), isNull);
    expect(s.adminSessionValid, isFalse);
    expect(s.loginUnified('kafaf.official.food@gmail.com',
        '12345678'), 'owner');
    expect(s.manageAdminDevice(deviceId, 'block',
        emailConfirmed: true), isNull);
    expect(s.loginUnified('kafaf.official.food@gmail.com',
        '12345678'), 'errDeviceBlocked');
    expect(s.manageAdminDevice(deviceId, 'unblock',
        emailConfirmed: true), isNull);
    expect(s.manageAdminDevice(deviceId, 'delete',
        emailConfirmed: true), isNull);
    expect(s.adminDevices, isEmpty);
  });
  test('owner protected and duplicate admin rejected', () {
    final s = owner();
    expect(s.deleteAdmin('owner', emailConfirmed: true),
        'errOwnerProtected');
    expect(s.addAdmin(name: 'B',
        email: 'kafaf.official.food@gmail.com',
        tempPassword: 'temp1234', permissions: {},
        emailConfirmed: true), 'errAdminExists');
  });
}
