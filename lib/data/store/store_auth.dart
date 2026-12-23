import '../models/customer_account.dart';
import '../services/password_hasher.dart';
import 'app_store.dart';
import 'store_persistence.dart';

/// Customer auth logic only. Returns an error text key, or null on
/// success. Owner (admin) PIN is separate and never touches this.
/// Supabase-ready: swap local list for Auth when AppConfig is filled.
extension StoreAuth on AppStore {
  static String digitsOnly(String s) => s.replaceAll(RegExp(r'[^0-9]'), '');
  static bool validPhone(String s) =>
      RegExp(r'^01[0-9]{9}$').hasMatch(digitsOnly(s));
  CustomerAccount? customerByPhone(String phone) {
    for (final c in customers) {
      if (c.phone == digitsOnly(phone)) return c;
    }
    return null;
  }
  /// Register: name + phone + address required, email optional.
  /// No SMS/OTP verification code.
  String? registerCustomer(String name, String phone,
      String password, String confirm,
      {String address = '', String email = ''}) {
    if (name.trim().length < 2) return 'errName';
    if (address.trim().length < 5) return 'errAddress';
    if (email.trim().isNotEmpty &&
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
            .hasMatch(email.trim())) return 'errEmail';
    if (!validPhone(phone)) return 'errPhone';
    if (password.length < 6) return 'errPasswordShort';
    if (password != confirm) return 'errPasswordMatch';
    final clean = digitsOnly(phone);
    if (customerByPhone(clean) != null) return 'errPhoneTaken';
    final salt = PasswordHasher.newSalt();
    customers = [...customers, CustomerAccount(
      name: name.trim(), phone: clean, salt: salt,
      passwordHash: PasswordHasher.hash(password, salt),
      createdAt: DateTime.now(), address: address.trim(),
      email: email.trim())];
    currentCustomerPhone = clean;
    refresh(); persist();
    return null;
  }
  String? loginCustomer(String phone, String password) {
    if (!validPhone(phone)) return 'errPhone';
    final c = customerByPhone(phone);
    if (c == null ||
        !PasswordHasher.verify(password, c.salt, c.passwordHash)) {
      return 'errBadLogin';
    }
    currentCustomerPhone = c.phone;
    refresh(); persist();
    return null;
  }
  String? changeCustomerPassword(String current, String next) {
    final c = currentCustomer;
    if (c == null) return 'errBadLogin';
    if (!PasswordHasher.verify(current, c.salt, c.passwordHash)) {
      return 'errBadLogin';
    }
    if (next.length < 6) return 'errPasswordShort';
    final salt = PasswordHasher.newSalt();
    final i = customers.indexWhere((e) => e.phone == c.phone);
    customers[i] = CustomerAccount(name: c.name, phone: c.phone,
      salt: salt, passwordHash: PasswordHasher.hash(next, salt),
      createdAt: c.createdAt, address: c.address, email: c.email);
    refresh(); persist(); return null;
  }
  void logoutCustomer() {
    currentCustomerPhone = null;
    refresh(); persist();
  }
}
