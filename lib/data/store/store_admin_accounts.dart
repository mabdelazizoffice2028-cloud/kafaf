import '../services/owner_email_service.dart';
import '../services/password_hasher.dart';
import 'app_store.dart';
import 'store_admin_session.dart';
import 'store_persistence.dart';
import 'store_sync.dart';

/// Admin login + remembered session on a trusted device.
extension StoreAdminLogin on AppStore {
  /// Returns 'owner' for owner (compat), 'admin', 'customer', error.
  String loginAdmin(String identifier, String password) {
    final a = adminByEmail(identifier);
    if (a == null) return 'customer';
    if (!a.active) return 'errAdminBlocked';
    if (a.isOwner) a.lockedUntil = ownerLockedUntil;
    if (a.lockedUntil != null && DateTime.now().isBefore(a.lockedUntil!))
      return 'ownerLock';
    final d = adminDeviceFor(a);
    if (d.blocked) {
      persist();
      return 'errDeviceBlocked';
    }
    if (!PasswordHasher.verify(password, a.salt, a.hash)) {
      a.failCount++;
      if (a.failCount >= 5) {
        a.lockedUntil = DateTime.now().add(const Duration(minutes: 15));
        a.failCount = 0;
      }
      if (a.isOwner) ownerLockedUntil = a.lockedUntil;
      persist();
      return a.lockedUntil != null && DateTime.now().isBefore(a.lockedUntil!)
          ? 'ownerLock'
          : 'errBadLogin';
    }
    a.failCount = 0;
    a.lockedUntil = null;
    if (a.isOwner) ownerLockedUntil = null;
    final wasTrusted = d.trusted;
    d.status = 'active';
    d.lastSeenAt = DateTime.now();
    // New/untrusted device: email code first once Supabase linked.
    d.trustedUntil = OwnerEmailService.linked && !wasTrusted
        ? null
        : DateTime.now().add(
            Duration(days: ownerTrustDays.clamp(1, 90)));
    currentAdminId = a.id;
    currentAdminDeviceId = d.id;
    if (a.isOwner) {
      ownerTrustedUntil = d.trustedUntil;
      ownerMustChangePassword = a.mustChangePassword;
    }
    enqueueSync('admin_devices', {
      'id': d.id,
      'admin_id': a.id,
      'status': d.status,
      'trusted_until': d.trustedUntil?.toIso8601String(),
    });
    refresh();
    persist();
    return a.isOwner ? 'owner' : 'admin';
  }

  void logoutAdmin({bool forgetSession = true}) {
    if (forgetSession) {
      currentAdminId = null;
      currentAdminDeviceId = null;
    }
    refresh();
    persist();
  }
}
