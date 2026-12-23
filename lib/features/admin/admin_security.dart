import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_owner_auth.dart';
import '../../widgets/app_snack.dart';
import '../account/change_password.dart';
import 'admin_accounts.dart';
import 'admin_sensitive.dart';
import 'admin_ui.dart';

/// Owner security settings: trust duration + revoke all devices.
class AdminSecurity extends StatelessWidget {
  final AppStore store;
  const AdminSecurity(this.store, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    return AdminSection(title: t.t('securityTitle'),
      icon: Icons.shield_outlined, children: [
        AdminNote(t.t('ownerCodeHint'), icon: Icons.mark_email_read),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: Text(t.t('trustDays'))),
          DropdownButton<int>(value: store.ownerTrustDays,
            items: [for (final d in [1, 7, 30, 90])
              DropdownMenuItem(value: d, child: Text('$d'))],
            onChanged: (v) { if (v != null) store.setOwnerTrustDays(v); }),
        ]),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: [
          OutlinedButton.icon(
            onPressed: () => showChangePassword(context, store, owner: true),
            icon: const Icon(Icons.lock_outline, size: 18),
            label: Text(t.t('changePassword'))),
          OutlinedButton.icon(
            onPressed: () => showChangeOwnerEmail(context, store),
            icon: const Icon(Icons.alternate_email, size: 18),
            label: Text(t.t('changeEmail'))),
        ]),
        const SizedBox(height: 8),
        OutlinedButton.icon(onPressed: () async {
          if (!await confirmSensitiveByEmail(context, store)) return;
          store.revokeOwnerTrust();
          if (context.mounted) {
            showAppSnack(context, t.t('revokeDone'));
          }
        }, icon: const Icon(Icons.phonelink_erase, size: 18),
          label: Text(t.t('revokeTrust'))),
        const SizedBox(height: 12),
        AdminAccounts(store),
      ]);
  }
}
