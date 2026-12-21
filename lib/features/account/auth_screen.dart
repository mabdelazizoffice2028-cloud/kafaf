import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_auth.dart';
import '../../widgets/app_snack.dart';
import '../../widgets/kafaf_logo.dart';

/// Customer login/register only. Owner entry lives elsewhere.
class AuthScreen extends StatefulWidget {
  final AppStore store;
  final bool startRegister;
  const AuthScreen(this.store, {super.key, this.startRegister = false});
  @override State<AuthScreen> createState() => _State();
}
class _State extends State<AuthScreen> {
  final name = TextEditingController(), phone = TextEditingController(),
      pass = TextEditingController(), confirm = TextEditingController(),
      address = TextEditingController(), email = TextEditingController();
  late bool register = widget.startRegister;
  bool showPass = false;
  @override void dispose() {
    for (final c in [name, phone, pass, confirm, address, email]) { c.dispose(); }
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final t = Texts(widget.store.arabic);
    return Scaffold(
      appBar: AppBar(title: Text(t.t('customerAccount'))),
      body: SafeArea(child: LayoutBuilder(builder: (_, box) =>
        SingleChildScrollView(padding: const EdgeInsets.all(20),
          child: Center(child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Center(child: KafafLogo(size: 110)),
              const SizedBox(height: 8),
              Text(register ? t.t('register') : t.t('login'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24,
                  fontWeight: FontWeight.bold)),
              Text(register ? t.t('registerHint') : t.t('loginHint'),
                textAlign: TextAlign.center),
              const SizedBox(height: 20),
              if (register) _field(name, t.t('yourName'),
                Icons.person, TextInputType.name),
              _field(phone, t.t('phone'), Icons.phone,
                TextInputType.phone),
              if (register) _field(address, t.t('address'),
                Icons.location_on, TextInputType.streetAddress),
              if (register) _field(email, t.t('emailOptional'),
                Icons.email, TextInputType.emailAddress),
              _field(pass, t.t('password'), Icons.lock,
                TextInputType.visiblePassword, secret: true),
              if (register) _field(confirm, t.t('confirmPassword'),
                Icons.lock_outline, TextInputType.visiblePassword,
                secret: true),
              const SizedBox(height: 8),
              ElevatedButton(onPressed: _submit,
                child: Text(register ? t.t('register') : t.t('login'))),
              TextButton(
                onPressed: () => setState(() => register = !register),
                child: Text(register
                    ? t.t('haveAccount') : t.t('noAccount'))),
              Text(t.t('guestHint'), textAlign: TextAlign.center),
            ])))))));
  }
  Widget _field(TextEditingController c, String hint, IconData icon,
      TextInputType type, {bool secret = false}) =>
    Padding(padding: const EdgeInsets.only(bottom: 12),
      child: TextField(controller: c, keyboardType: type,
        obscureText: secret && !showPass,
        decoration: InputDecoration(hintText: hint,
          prefixIcon: Icon(icon),
          suffixIcon: secret ? IconButton(
            icon: Icon(showPass
                ? Icons.visibility_off : Icons.visibility),
            onPressed: () => setState(() => showPass = !showPass))
            : null)));
  void _submit() {
    final t = Texts(widget.store.arabic);
    final err = register
        ? widget.store.registerCustomer(
            name.text, phone.text, pass.text, confirm.text,
            address: address.text, email: email.text)
        : widget.store.loginCustomer(phone.text, pass.text);
    if (err != null) { showAppSnack(context, t.t(err)); return; }
    showAppSnack(context,
        t.t(register ? 'accountCreated' : 'loggedIn'));
    Navigator.pop(context);
  }
}
