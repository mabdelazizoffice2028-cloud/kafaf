import '../models/admin_account.dart'; import '../services/owner_email_service.dart';
import '../services/password_hasher.dart'; import 'app_store.dart'; import 'store_admin_accounts.dart';
import 'store_admin_session.dart'; import 'store_persistence.dart'; import 'store_sync.dart';
/// Unified login: owner/admins sign in like any user. Remembered
/// trusted device avoids login each time; email code only for a
/// new/untrusted device or sensitive actions, once Supabase linked.
extension StoreOwnerAuth on AppStore { bool get ownerLocked => ownerLockedUntil != null &&
      DateTime.now().isBefore(ownerLockedUntil!); bool get ownerDeviceTrusted => adminSessionValid ||
      (ownerTrustedUntil != null &&
          DateTime.now().isBefore(ownerTrustedUntil!)); bool get ownerNeedsCode =>
      OwnerEmailService.linked && !adminSessionValid; bool isOwnerEmail(String id) =>
      id.trim().toLowerCase() == ownerEmail.trim().toLowerCase();
  String loginUnified(String id, String password) =>
      loginAdmin(id, password); bool checkOwnerPin(String pin) =>
      loginUnified(ownerEmail, pin) == 'owner'; AdminAccount get _me { ensureAdminAccounts();
    return currentAdmin ??
        adminAccounts.firstWhere((a) => a.isOwner);
  }
  String? changeOwnerPassword(String current, String next) { final a = _me;
    if (!PasswordHasher.verify(current, a.salt, a.hash)) { return 'errBadLogin';
    }
    if (next.length < 8 || !RegExp(r'[A-Za-z]').hasMatch(next) ||
        !RegExp(r'[0-9]').hasMatch(next) || next == '12345678') { return 'errStrongPassword';
    }
    a.salt = PasswordHasher.newSalt(); a.hash = PasswordHasher.hash(next, a.salt); a.mustChangePassword = false;
    if (a.isOwner) { ownerSalt = a.salt; ownerHash = a.hash; adminPin = next; ownerMustChangePassword = false;
    }
    enqueueSync('admin_accounts', {'id': a.id, 'password_changed_at': DateTime.now().toIso8601String()});
    // Other devices must log in again; this trusted device stays.
    for (final d in adminDevices) {
      if (d.adminId == a.id && d.id != currentAdminDeviceId &&
          d.status == 'active') {
        d.status = 'revoked'; d.trustedUntil = null;
      }
    }
    refresh(); persist(); return null;
  }
  String? changeOwnerEmail(String currentPassword, String newEmail) {
    final a = _me;
    if (!PasswordHasher.verify(currentPassword, a.salt, a.hash)) {
      return 'errBadLogin';
    }
    final e = newEmail.trim().toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e)) {
      return 'errEmail';
    }
    if (adminAccounts.any((x) => x.id != a.id &&
        x.email.toLowerCase() == e)) return 'errAdminExists';
    a.email = e; if (a.isOwner) ownerEmail = e;
    refresh(); persist(); return null;
  }
  bool get canSendOwnerCode {
    final cutoff = DateTime.now().subtract(const Duration(hours: 1));
    ownerCodeSends.removeWhere((e) =>
        (DateTime.tryParse(e) ?? cutoff).isBefore(cutoff));
    return ownerCodeSends.length < 2;
  }
  Future<bool> sendOwnerCode({String? email}) async {
    if (!canSendOwnerCode) return false;
    final ok = await OwnerEmailService.sendCode(
        email: email ?? currentAdmin?.email ?? ownerEmail);
    if (ok) {
      ownerCodeSends.add(DateTime.now().toIso8601String()); persist();
    }
    return ok;
  }
  Future<bool> verifyOwnerCode(String code, {String? email}) async {
    final ok = await OwnerEmailService.verifyCode(code,
        email: email ?? currentAdmin?.email ?? ownerEmail);
    if (ok) trustOwnerDevice();
    return ok;
  }
  void trustOwnerDevice() {
    ownerTrustedUntil = DateTime.now()
        .add(Duration(days: ownerTrustDays.clamp(1, 90)));
    final d = currentAdminDevice;
    if (d != null && !d.blocked) {
      d.status = 'active'; d.trustedUntil = ownerTrustedUntil;
      d.lastSeenAt = DateTime.now();
    }
    persist();
  }
  void setOwnerTrustDays(int days) {
    ownerTrustDays = days.clamp(1, 90);
    if (ownerDeviceTrusted) trustOwnerDevice();
    persist();
  }
  void revokeOwnerTrust() {
    ownerTrustedUntil = null; ownerTrustEpoch++;
    for (final d in adminDevices) {
      if (d.status == 'active') {
        d.status = 'revoked'; d.trustedUntil = null;
      }
    }
    currentAdminId = null; currentAdminDeviceId = null;
    enqueueSync('owner_security',
        {'id': 'owner', 'trust_epoch': ownerTrustEpoch});
    refresh(); persist();
  }
}
