import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_admin_session.dart';
import '../../data/store/store_owner_auth.dart';
import '../../widgets/app_snack.dart';

/// Email confirmation gate for sensitive admin/device actions.
/// Returns true only after a verified email code. Until Supabase
/// is linked it explains and returns false; nothing executes.
Future<bool> confirmSensitiveByEmail(
    BuildContext context, AppStore store) async {
  final t = Texts(store.arabic);
  if (!store.sensitiveEmailLinked) {
    showAppSnack(context, t.t('sensitiveNotLinked'));
    return false;
  }
  final code = TextEditingController();
  var sent = false, busy = false;
  final ok = await showDialog<bool>(context: context,
    builder: (ctx) => StatefulBuilder(builder: (ctx, setState) =>
      AlertDialog(title: Text(t.t('sensitiveTitle')),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(t.t('sensitiveHint')),
          Text(store.currentAdmin?.email ?? store.ownerEmail),
          TextField(controller: code,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
                labelText: t.t('ownerCode'))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false),
            child: Text(t.t('cancel'))),
          TextButton(onPressed: busy ? null : () async {
            setState(() => busy = true);
            sent = await store.sendOwnerCode();
            if (ctx.mounted) {
              setState(() => busy = false);
              showAppSnack(ctx, t.t(sent
                  ? 'ownerCodeSent' : 'ownerCodeWait'));
            }
          }, child: Text(t.t('sendOwnerCode'))),
          ElevatedButton(onPressed: busy ? null : () async {
            setState(() => busy = true);
            final good = await store.verifyOwnerCode(code.text);
            if (ctx.mounted) Navigator.pop(ctx, good);
          }, child: Text(t.t('confirmChange'))),
        ])));
  code.dispose();
  if (ok != true && context.mounted) {
    showAppSnack(context, t.t('errEmailConfirmRequired'));
  }
  return ok == true;
}
