import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../data/models/admin_account.dart';
import '../../data/store/app_store.dart';
import 'admin_field.dart';

Widget _perms(Texts t, Set<String> perms, void Function() refresh) =>
  Column(mainAxisSize: MainAxisSize.min, children: [
    adminTitle(t.t('permissions')),
    for (final p in AdminPermissions.all)
      CheckboxListTile(dense: true, value: perms.contains(p),
        title: Text(t.t(
            'perm${p[0].toUpperCase()}${p.substring(1)}')),
        onChanged: (v) {
          v == true ? perms.add(p) : perms.remove(p); refresh();
        }),
  ]);
Future<(String, String, String, Set<String>)?> showAddAdminDialog(
    BuildContext c, AppStore store) async {
  final t = Texts(store.arabic);
  final name = TextEditingController(), email = TextEditingController(),
      pass = TextEditingController();
  final perms = <String>{AdminPermissions.orders,
    AdminPermissions.products};
  final ok = await showDialog<bool>(context: c,
    builder: (ctx) => StatefulBuilder(builder: (ctx, setState) =>
      AlertDialog(title: Text(t.t('addAdmin')),
        content: SingleChildScrollView(child: Column(
          mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: name, decoration:
            InputDecoration(labelText: t.t('adminName'))),
          TextField(controller: email,
            keyboardType: TextInputType.emailAddress, decoration:
            InputDecoration(labelText: t.t('adminEmail'))),
          TextField(controller: pass, obscureText: true, decoration:
            InputDecoration(labelText: t.t('tempPassword'))),
          _perms(t, perms, () => setState(() {})),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false),
            child: Text(t.t('cancel'))),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true),
            child: Text(t.t('addAdmin'))),
        ])));
  final r = ok == true
      ? (name.text, email.text, pass.text, perms) : null;
  name.dispose(); email.dispose(); pass.dispose();
  return r;
}
Future<Set<String>?> showEditAdminDialog(
    BuildContext c, AppStore store, AdminAccount a) async {
  final t = Texts(store.arabic);
  final perms = Set<String>.of(a.permissions);
  final ok = await showDialog<bool>(context: c,
    builder: (ctx) => StatefulBuilder(builder: (ctx, setState) =>
      AlertDialog(title: Text(t.t('editAdmin')),
        content: SingleChildScrollView(child: Column(
          mainAxisSize: MainAxisSize.min, children: [
          Text(a.email),
          _perms(t, perms, () => setState(() {})),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false),
            child: Text(t.t('cancel'))),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true),
            child: Text(t.t('savePermissions'))),
        ])));
  return ok == true ? perms : null;
}
