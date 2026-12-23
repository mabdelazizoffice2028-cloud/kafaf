import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_auth.dart';
import '../../data/store/store_owner_auth.dart';
import '../../widgets/app_snack.dart';

/// Change-password dialog for any user; owner variant in settings.
void showChangePassword(BuildContext context, AppStore store,
    {bool owner = false}) {
  final t = Texts(store.arabic);
  final cur = TextEditingController(), next = TextEditingController();
  showDialog(context: context, builder: (_) => AlertDialog(
    title: Text(t.t('changePassword')),
    content: Column(mainAxisSize: MainAxisSize.min, children: [
      Text(t.t('changePassHint')),
      TextField(controller: cur, obscureText: true,
        decoration: InputDecoration(labelText: t.t('currentPassword'))),
      TextField(controller: next, obscureText: true,
        decoration: InputDecoration(labelText: t.t('newPassword'))),
    ]),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context),
        child: Text(t.t('cancel'))),
      ElevatedButton(onPressed: () {
        final err = owner
            ? store.changeOwnerPassword(cur.text, next.text)
            : store.changeCustomerPassword(cur.text, next.text);
        if (err != null) { showAppSnack(context, t.t(err)); return; }
        Navigator.pop(context);
        showAppSnack(context, t.t('passChanged'));
      }, child: Text(t.t('save'))),
    ]));
}
void showChangeOwnerEmail(BuildContext context, AppStore store) {
  final t = Texts(store.arabic);
  final cur = TextEditingController(), mail = TextEditingController();
  showDialog(context: context, builder: (_) => AlertDialog(
    title: Text(t.t('changeEmail')),
    content: Column(mainAxisSize: MainAxisSize.min, children: [
      Text(store.ownerEmail),
      TextField(controller: mail, keyboardType: TextInputType.emailAddress,
        decoration: InputDecoration(labelText: t.t('newEmail'))),
      TextField(controller: cur, obscureText: true,
        decoration: InputDecoration(labelText: t.t('currentPassword'))),
    ]),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context),
        child: Text(t.t('cancel'))),
      ElevatedButton(onPressed: () {
        final err = store.changeOwnerEmail(cur.text, mail.text);
        if (err != null) { showAppSnack(context, t.t(err)); return; }
        Navigator.pop(context);
        showAppSnack(context, t.t('emailChanged'));
      }, child: Text(t.t('confirmChange'))),
    ]));
}
