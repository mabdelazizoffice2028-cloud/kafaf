import '../models/admin_account.dart';
import '../models/admin_device.dart';
import '../services/owner_email_service.dart';
import '../services/password_hasher.dart';
import 'app_store.dart';
/// Multi-admin accounts, permissions, remembered trusted devices.
/// Sensitive management actions require email confirmation: callers
/// pass emailConfirmed only after OwnerEmailService.verifyCode().
/// Until Supabase is linked that verification cannot succeed, so
/// sensitive actions stay blocked instead of silently executing.
extension StoreAdminAccounts on AppStore {
  AdminAccount? get currentAdmin {
    for (final a in adminAccounts) {
      if (a.id == currentAdminId && a.active) return a;
    }
    return null;
  }
  AdminDevice? get currentAdminDevice {
    for (final d in adminDevices) {
      if (d.id == currentAdminDeviceId) return d;
    }
    return null;
  }
  bool get adminSessionValid =>
      currentAdmin != null &&
      currentAdminDevice != null &&
      currentAdminDevice!.adminId == currentAdminId &&
      currentAdminDevice!.trusted;
  bool adminCan(String p) => currentAdmin?.can(p) ?? false;
  String get _installId {
    if (adminInstallId.isEmpty) {
      adminInstallId = PasswordHasher.newSalt();
    }
    return adminInstallId;
  }
  void ensureAdminAccounts() {
    if (adminAccounts.any((a) => a.isOwner)) return;
    if (ownerHash.isEmpty) {
      ownerSalt = PasswordHasher.newSalt();
      ownerHash = PasswordHasher.hash('12345678', ownerSalt);
    }
    adminAccounts.insert(
      0,
      AdminAccount(
        id: 'owner',
        name: '',
        email: ownerEmail,
        salt: ownerSalt,
        hash: ownerHash,
        role: 'owner',
        permissions: AdminPermissions.all.toSet(),
        mustChangePassword: ownerMustChangePassword,
      ),
    );
  }
  AdminAccount? adminByEmail(String email) {
    ensureAdminAccounts();
    final e = email.trim().toLowerCase();
    for (final a in adminAccounts) {
      if (a.email.trim().toLowerCase() == e) return a;
    }
    return null;
  }
  AdminDevice adminDeviceFor(AdminAccount a) {
    for (final d in adminDevices) {
      if (d.adminId == a.id && d.installId == _installId) return d;
    }
    final d = AdminDevice(
      id: PasswordHasher.newSalt(),
      adminId: a.id,
      installId: _installId,
      name: '',
    );
    adminDevices.add(d);
    return d;
  }
  String? sensitiveGate(bool c) =>
      c ? null : 'errEmailConfirmRequired';
  bool get sensitiveEmailLinked => OwnerEmailService.linked;
}
