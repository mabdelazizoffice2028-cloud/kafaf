/// Admin account + trusted-device records. Ready to mirror to
/// Supabase tables admin_accounts/admin_devices after linking;
/// password hashes never leave the device in sync payloads.
class AdminPermissions {
  static const orders = 'orders', products = 'products';
  static const reports = 'reports', customers = 'customers';
  static const coupons = 'coupons', settings = 'settings';
  static const admins = 'admins';
  static const all = [
    orders,
    products,
    reports,
    customers,
    coupons,
    settings,
    admins,
  ];
}

class AdminAccount {
  String id, name, email, salt, hash, role;
  Set<String> permissions;
  bool active, mustChangePassword;
  int failCount;
  DateTime? lockedUntil;
  AdminAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.salt,
    required this.hash,
    this.role = 'admin',
    Set<String>? permissions,
    this.active = true,
    this.mustChangePassword = true,
    this.failCount = 0,
    this.lockedUntil,
  }) : permissions = permissions ?? {};
  bool get isOwner => role == 'owner';
  bool can(String p) => isOwner || permissions.contains(p);
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'salt': salt,
    'hash': hash,
    'role': role,
    'permissions': permissions.toList(),
    'active': active,
    'mustChangePassword': mustChangePassword,
    'failCount': failCount,
    'lockedUntil': lockedUntil?.toIso8601String(),
  };
  factory AdminAccount.fromJson(Map<String, dynamic> j) => AdminAccount(
    id: '${j['id']}',
    name: '${j['name'] ?? ''}',
    email: '${j['email'] ?? ''}',
    salt: '${j['salt'] ?? ''}',
    hash: '${j['hash'] ?? ''}',
    role: '${j['role'] ?? 'admin'}',
    permissions: ((j['permissions'] ?? []) as List).map((e) => '$e').toSet(),
    active: j['active'] != false,
    mustChangePassword: j['mustChangePassword'] == true,
    failCount: (j['failCount'] ?? 0) as int,
    lockedUntil: DateTime.tryParse('${j['lockedUntil'] ?? ''}'),
  );
}

