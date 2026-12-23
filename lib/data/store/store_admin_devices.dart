import '../models/admin_account.dart';
import 'app_store.dart';
import 'store_admin_session.dart';
import 'store_persistence.dart';
import 'store_sync.dart';

/// Device management; every action is sensitive and requires
/// email confirmation verified by the caller (see accounts file).
extension StoreAdminDevices on AppStore {
  /// action: delete | logout | block | unblock
  String? manageAdminDevice(
    String deviceId,
    String action, {
    required bool emailConfirmed,
  }) {
    final g = sensitiveGate(emailConfirmed);
    if (g != null) return g;
    // Unblock/delete after email confirmation also rescues a
    // sole blocked device; all other actions need admins permission.
    if (!adminCan(AdminPermissions.admins) &&
        action != 'unblock' && action != 'delete') {
      return 'errNoPermission';
    }
    final d = adminDevices.where((e) => e.id == deviceId).firstOrNull;
    if (d == null) return 'errDeviceMissing';
    if (action == 'delete') {
      adminDevices.remove(d);
    } else if (action == 'logout') {
      d.status = 'revoked';
      d.trustedUntil = null;
    } else if (action == 'block') {
      d.status = 'blocked';
      d.trustedUntil = null;
    } else if (action == 'unblock') {
      d.status = 'revoked';
      d.trustedUntil = null;
    } else {
      return 'errGeneric';
    }
    if (currentAdminDeviceId == deviceId && action != 'unblock') {
      currentAdminId = null;
      currentAdminDeviceId = null;
      ownerTrustedUntil = null;
    }
    enqueueSync('admin_devices', {
      'id': deviceId,
      'status': action == 'delete' ? 'deleted' : d.status,
    });
    refresh();
    persist();
    return null;
  }

}
