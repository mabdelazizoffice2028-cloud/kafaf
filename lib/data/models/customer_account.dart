/// Customer account model only. Password is never stored in plain text:
/// only a salted SHA-256 hash (see PasswordHasher). Supabase-ready:
/// the same fields map to a `customers` table / Auth user later.
class CustomerAccount {
  final String name, phone, salt, passwordHash;
  final DateTime createdAt;
  const CustomerAccount({required this.name, required this.phone,
    required this.salt, required this.passwordHash,
    required this.createdAt});
  Map<String, dynamic> toJson() => {'name': name, 'phone': phone,
    'salt': salt, 'passwordHash': passwordHash,
    'createdAt': createdAt.toIso8601String()};
  factory CustomerAccount.fromJson(Map<String, dynamic> j) =>
      CustomerAccount(name: j['name'] as String,
        phone: j['phone'] as String, salt: j['salt'] as String,
        passwordHash: j['passwordHash'] as String,
        createdAt: DateTime.tryParse('${j['createdAt']}') ??
            DateTime.now());
}
