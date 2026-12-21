/// Customer account model only. Password is never stored in plain text:
/// only a salted SHA-256 hash (see PasswordHasher). Supabase-ready:
/// the same fields map to a `customers` table / Auth user later.
class CustomerAccount {
  final String name, phone, salt, passwordHash, address, email;
  final DateTime createdAt;
  const CustomerAccount({required this.name, required this.phone,
    required this.salt, required this.passwordHash,
    required this.createdAt, this.address = '', this.email = ''});
  Map<String, dynamic> toJson() => {'name': name, 'phone': phone,
    'salt': salt, 'passwordHash': passwordHash,
    'createdAt': createdAt.toIso8601String(),
    'address': address, 'email': email};
  factory CustomerAccount.fromJson(Map<String, dynamic> j) =>
      CustomerAccount(name: j['name'] as String,
        phone: j['phone'] as String, salt: j['salt'] as String,
        passwordHash: j['passwordHash'] as String,
        createdAt: DateTime.tryParse('${j['createdAt']}') ??
            DateTime.now(),
        address: (j['address'] ?? '') as String,
        email: (j['email'] ?? '') as String);
}
