import '../services/owner_email_service.dart'; import '../services/password_hasher.dart';
import 'app_store.dart'; import 'store_persistence.dart';
import 'store_sync.dart';

/// Unified login security: owner signs in like any user with the
/// approved email + password (salted hash). Lockout, trusted device,
/// email code only when untrusted/linked (free limit: 2/hour).
extension StoreOwnerAuth on AppStore {
  bool get ownerLocked =>
      ownerLockedUntil != null && DateTime.now().isBefore(ownerLockedUntil!);
  bool get ownerDeviceTrusted => ownerTrustedUntil != null &&
      DateTime.now().isBefore(ownerTrustedUntil!);
  bool get ownerNeedsCode => OwnerEmailService.linked && !ownerDeviceTrusted;
  void _ensureOwnerCredential() {
    if (ownerHash.isNotEmpty) return;
    ownerSalt = PasswordHasher.newSalt();
    ownerHash = PasswordHasher.hash('12345678', ownerSalt);
  }
  bool isOwnerEmail(String id) =>
      id.trim().toLowerCase() == ownerEmail.trim().toLowerCase();
  /// Returns 'owner', 'customer', or an error text key.
  String loginUnified(String identifier, String password) {
    if (isOwnerEmail(identifier)) {
      if (ownerLocked) return 'ownerLock';
      _ensureOwnerCredential();
      if (PasswordHasher.verify(password, ownerSalt, ownerHash)) {
        ownerFailCount = 0; ownerLockedUntil = null; persist();
        return 'owner';
      }
      ownerFailCount++;
      if (ownerFailCount >= 5) {
        ownerLockedUntil = DateTime.now().add(const Duration(minutes: 15));
        ownerFailCount = 0; }
      persist();
      return ownerLocked ? 'ownerLock' : 'errBadLogin';
    }
    return 'customer';
  }
  bool checkOwnerPin(String pin) => loginUnified(ownerEmail, pin) == 'owner';
  String? changeOwnerPassword(String current, String next) {
    _ensureOwnerCredential();
    if (!PasswordHasher.verify(current, ownerSalt, ownerHash)) {
      return 'errBadLogin';
    }
    if (next.length < 8 || !RegExp(r'[A-Za-z]').hasMatch(next) ||
        !RegExp(r'[0-9]').hasMatch(next) || next == '12345678') {
      return 'errStrongPassword';
    }
    ownerSalt = PasswordHasher.newSalt();
    ownerHash = PasswordHasher.hash(next, ownerSalt); adminPin = next;
    ownerMustChangePassword = false;
    enqueueSync('owner_security', {'id': 'owner',
      'password_changed_at': DateTime.now().toIso8601String()});
    revokeOwnerTrust();
    persist(); return null;
  }
  String? changeOwnerEmail(String currentPassword, String newEmail) {
    _ensureOwnerCredential();
    if (!PasswordHasher.verify(currentPassword, ownerSalt, ownerHash)) {
      return 'errBadLogin';
    }
    final e = newEmail.trim().toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e)) return 'errEmail';
    ownerEmail = e;
    revokeOwnerTrust();
    persist(); return null;
  }
  bool get canSendOwnerCode {
    final cutoff = DateTime.now().subtract(const Duration(hours: 1));
    ownerCodeSends.removeWhere((e) =>
        (DateTime.tryParse(e) ?? cutoff).isBefore(cutoff));
    return ownerCodeSends.length < 2;
  }
  Future<bool> sendOwnerCode() async {
    if (!canSendOwnerCode) return false;
    final ok = await OwnerEmailService.sendCode();
    if (ok) { ownerCodeSends.add(DateTime.now().toIso8601String()); persist(); }
    return ok;
  }
  Future<bool> verifyOwnerCode(String code) async {
    final ok = await OwnerEmailService.verifyCode(code);
    if (ok) trustOwnerDevice();
    return ok;
  }
  void trustOwnerDevice() {
    ownerTrustedUntil = DateTime.now()
        .add(Duration(days: ownerTrustDays.clamp(1, 90)));
    persist(); }
  void setOwnerTrustDays(int days) {
    ownerTrustDays = days.clamp(1, 90);
    if (ownerDeviceTrusted) trustOwnerDevice();
    persist(); }
  void revokeOwnerTrust() {
    ownerTrustedUntil = null;
    ownerTrustEpoch++;
    enqueueSync('owner_security',
        {'id': 'owner', 'trust_epoch': ownerTrustEpoch});
    refresh(); persist();
  }
}
