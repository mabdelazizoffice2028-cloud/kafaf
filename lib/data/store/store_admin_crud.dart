import '../models/admin_account.dart';
import '../services/password_hasher.dart';
import 'app_store.dart';
import 'store_admin_session.dart';
import 'store_admin_accounts.dart';
import 'store_persistence.dart';
import 'store_sync.dart';
/// Admin CRUD; sensitive, email-confirmed by caller only.
extension StoreAdminCrud on AppStore {
  String? addAdmin({
    required String name,
    required String email,
    required String tempPassword,
    required Set<String> permissions,
    required bool emailConfirmed,
  }) {
    final g = sensitiveGate(emailConfirmed);
    if (g != null) return g;
    if (!adminCan(AdminPermissions.admins)) return 'errNoPermission';
    final e = email.trim().toLowerCase();
    if (name.trim().isEmpty) return 'errName';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e)) {
      return 'errEmail';
    }
    if (adminByEmail(e) != null) return 'errAdminExists';
    if (tempPassword.length < 8) return 'errStrongPassword';
    final salt = PasswordHasher.newSalt();
    final a = AdminAccount(
      id: PasswordHasher.newSalt(),
      name: name.trim(),
      email: e,
      salt: salt,
      hash: PasswordHasher.hash(tempPassword, salt),
      permissions: permissions.where(AdminPermissions.all.contains).toSet(),
    );
    adminAccounts.add(a);
    enqueueSync('admin_accounts', {
      'id': a.id,
      'name': a.name,
      'email': a.email,
      'role': a.role,
      'permissions': a.permissions.toList(),
      'active': true,
    });
    refresh();
    persist();
    return null;
  }
  String? updateAdmin(
    String id, {
    String? name,
    Set<String>? permissions,
    bool? active,
    required bool emailConfirmed,
  }) {
    final g = sensitiveGate(emailConfirmed);
    if (g != null) return g;
    if (!adminCan(AdminPermissions.admins)) return 'errNoPermission';
    for (final a in adminAccounts) {
      if (a.id != id) continue;
      if (a.isOwner && active == false) return 'errOwnerProtected';
      if (name != null && name.trim().isNotEmpty) a.name = name.trim();
      if (permissions != null && !a.isOwner) {
        a.permissions = permissions
            .where(AdminPermissions.all.contains)
            .toSet();
      }
      if (active != null) a.active = active;
      if (!a.active && currentAdminId == a.id) logoutAdmin();
      enqueueSync('admin_accounts', {
        'id': a.id,
        'name': a.name,
        'permissions': a.permissions.toList(),
        'active': a.active,
      });
      refresh();
      persist();
      return null;
    }
    return 'errAdminMissing';
  }
  String? deleteAdmin(String id, {required bool emailConfirmed}) {
    final g = sensitiveGate(emailConfirmed);
    if (g != null) return g;
    if (!adminCan(AdminPermissions.admins)) return 'errNoPermission';
    final a = adminAccounts.where((e) => e.id == id).firstOrNull;
    if (a == null) return 'errAdminMissing';
    if (a.isOwner || a.id == currentAdminId) {
      return 'errOwnerProtected';
    }
    adminAccounts.remove(a);
    adminDevices.removeWhere((d) => d.adminId == id);
    enqueueSync('admin_accounts', {'id': id, 'deleted': true});
    refresh();
    persist();
    return null;
  }
}
