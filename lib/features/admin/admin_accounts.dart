import 'package:flutter/material.dart'; import '../../core/texts/app_texts.dart';
import '../../data/models/admin_account.dart'; import '../../data/store/app_store.dart';
import '../../data/store/store_admin_crud.dart'; import '../../data/store/store_admin_devices.dart';
import '../../data/store/store_admin_session.dart'; import '../../widgets/app_snack.dart';
import 'admin_account_dialogs.dart'; import 'admin_field.dart';
import 'admin_sensitive.dart'; import 'admin_ui.dart'; 
/// Multi-admin + trusted-device management (email-confirmed).
class AdminAccounts extends StatelessWidget {
  final AppStore store; const AdminAccounts(this.store, {super.key});
  @override Widget build(BuildContext context) { final t = Texts(store.arabic);
    if (!store.adminCan(AdminPermissions.admins)) { return const SizedBox.shrink();
    }
    return AdminSection(title: t.t('adminsTitle'), icon: Icons.admin_panel_settings, children: [
      AdminNote(t.t('rememberedDevice'), icon: Icons.phone_android), const SizedBox(height: 8),
      for (final a in store.adminAccounts)
        ListTile(dense: true, leading: Icon(a.isOwner
              ? Icons.workspace_premium : Icons.person), title: Text(a.name.isEmpty ? a.email : a.name),
          subtitle: Text('${a.email}\n'
              '${t.t(a.isOwner ? 'ownerRole' : 'adminRole')} · '
              '${t.t(a.active ? 'active' : 'blocked')}'), isThreeLine: true, trailing: PopupMenuButton<String>(
            onSelected: (v) => _adminAction(context, a, v),
            itemBuilder: (_) => [
              if (!a.isOwner) PopupMenuItem(value: 'edit',
                child: Text(t.t('editAdmin'))),
              if (!a.isOwner) PopupMenuItem(
                value: a.active ? 'block' : 'unblock',
                child: Text(t.t(a.active
                    ? 'blockAdmin' : 'unblockAdmin'))),
              if (!a.isOwner) PopupMenuItem(value: 'delete',
                child: Text(t.t('deleteAdmin'))),
            ])),
      OutlinedButton.icon(onPressed: () => _addAdmin(context),
        icon: const Icon(Icons.person_add, size: 18),
        label: Text(t.t('addAdmin'))),
      const Divider(height: 28),
      adminTitle(t.t('devicesTitle')),
      for (final d in store.adminDevices)
        ListTile(dense: true,
          leading: const Icon(Icons.devices),
          title: Text(d.id == store.currentAdminDeviceId
              ? t.t('thisDevice') : d.id.substring(0, 8)),
          subtitle: Text('${_adminEmail(d.adminId)}\n'
              '${t.t(d.blocked ? 'blocked' : d.revoked
                  ? 'deviceRevoked' : 'active')} · '
              '${t.t('lastSeen')}: '
              '${d.lastSeenAt.toIso8601String().substring(0, 10)}'),
          isThreeLine: true,
          trailing: PopupMenuButton<String>(
            onSelected: (v) => _deviceAction(context, d.id, v),
            itemBuilder: (_) => [
              PopupMenuItem(value: 'logout',
                child: Text(t.t('deviceLogout'))),
              PopupMenuItem(value: d.blocked ? 'unblock' : 'block',
                child: Text(t.t(d.blocked
                    ? 'deviceUnblock' : 'deviceBlock'))),
              PopupMenuItem(value: 'delete',
                child: Text(t.t('deviceDelete'))),
            ])),
    ]);
  }
  String _adminEmail(String id) {
    for (final a in store.adminAccounts) {
      if (a.id == id) return a.email;
    } return id;
  }
  Future<void> _run(BuildContext c,
      String? Function() action) async {
    if (!await confirmSensitiveByEmail(c, store)) return;
    final err = action();
    if (c.mounted) {
      showAppSnack(c, Texts(store.arabic)
          .t(err ?? 'saved'));
    }
  }
  void _adminAction(BuildContext c, AdminAccount a, String v) {
    if (v == 'edit') {
      showEditAdminDialog(c, store, a).then((perms) {
        if (perms != null && c.mounted) {
          _run(c, () => store.updateAdmin(a.id,
            permissions: perms, emailConfirmed: true));
        }
      });
      return;
    }
    _run(c, () => v == 'delete'
        ? store.deleteAdmin(a.id, emailConfirmed: true)
        : store.updateAdmin(a.id, active: v == 'unblock',
            emailConfirmed: true));
  }
  void _deviceAction(BuildContext c, String id, String v) =>
      _run(c, () => store.manageAdminDevice(id, v,
          emailConfirmed: true));  Future<void> _addAdmin(BuildContext c) async {
    final r = await showAddAdminDialog(c, store);
    if (r != null && c.mounted) {
      await _run(c, () => store.addAdmin(name: r.$1, email: r.$2,
        tempPassword: r.$3, permissions: r.$4,
        emailConfirmed: true));
    }
  }
}
