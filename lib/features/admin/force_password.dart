import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_owner_auth.dart';
import '../../widgets/app_snack.dart';
import '../../widgets/kafaf_logo.dart';
import 'admin_ui.dart';

/// Mandatory first-login password change. No skip, no back.
class ForcePasswordScreen extends StatefulWidget {
  final AppStore store;
  final VoidCallback onDone;
  const ForcePasswordScreen(this.store, this.onDone, {super.key});
  @override State<ForcePasswordScreen> createState() => _State();
}
class _State extends State<ForcePasswordScreen> {
  final cur = TextEditingController(), next = TextEditingController(),
      confirm = TextEditingController();
  @override void dispose() { cur.dispose(); next.dispose(); confirm.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final t = Texts(widget.store.arabic);
    return PopScope(canPop: false,
      child: Scaffold(appBar: AppBar(title: Text(t.t('mustChangePass')),
          automaticallyImplyLeading: false),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          const Center(child: KafafLogo(size: 84)),
          const SizedBox(height: 16),
          AdminNote(t.t('mustChangeHint'), icon: Icons.lock_reset),
          const SizedBox(height: 12),
          TextField(controller: cur, obscureText: true,
            decoration: InputDecoration(labelText: t.t('currentPassword'))),
          const SizedBox(height: 12),
          TextField(controller: next, obscureText: true,
            decoration: InputDecoration(labelText: t.t('newPassword'))),
          const SizedBox(height: 12),
          TextField(controller: confirm, obscureText: true,
            decoration:
                InputDecoration(labelText: t.t('confirmNewPassword'))),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: _save, child: Text(t.t('save'))),
        ])));
  }
  void _save() {
    final t = Texts(widget.store.arabic);
    if (next.text != confirm.text) {
      showAppSnack(context, t.t('errPasswordMatch')); return;
    }
    final err = widget.store.changeOwnerPassword(cur.text, next.text);
    if (err != null) { showAppSnack(context, t.t(err)); return; }
    showAppSnack(context, t.t('passChanged'));
    widget.onDone();
  }
}
