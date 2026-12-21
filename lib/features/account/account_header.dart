import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../core/theme/app_colors.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_auth.dart';
import '../../widgets/app_snack.dart';
import 'auth_screen.dart';

/// Customer identity card: guest vs logged-in customer. No owner here.
class AccountHeader extends StatelessWidget {
  final AppStore store;
  const AccountHeader(this.store, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    final c = store.currentCustomer;
    return Card(child: Padding(padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
        Row(children: [
          const CircleAvatar(radius: 30,
            backgroundColor: AppColors.beige,
            child: Icon(Icons.person, size: 34,
              color: AppColors.oliveDark)),
          const SizedBox(width: 12),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(c == null ? t.t('guest')
                : '${t.t('welcome')} ${c.name}',
              style: const TextStyle(fontSize: 20,
                fontWeight: FontWeight.bold)),
            Text(c == null ? t.t('customerAccount') : c.phone),
          ])),
        ]),
        const SizedBox(height: 12),
        if (c == null) ...[
          Text(t.t('guestHint')),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            ElevatedButton.icon(
              onPressed: () => _open(context, false),
              icon: const Icon(Icons.login),
              label: Text(t.t('login'))),
            OutlinedButton.icon(
              onPressed: () => _open(context, true),
              icon: const Icon(Icons.person_add),
              label: Text(t.t('register'))),
          ]),
        ] else
          OutlinedButton.icon(
            onPressed: () {
              store.logoutCustomer();
              showAppSnack(context, t.t('loggedOut'));
            },
            icon: const Icon(Icons.logout),
            label: Text(t.t('logout'))),
      ])));
  }
  void _open(BuildContext context, bool register) =>
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => AuthScreen(store, startRegister: register)));
}
