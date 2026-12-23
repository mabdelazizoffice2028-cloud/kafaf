import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_design.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_owner_auth.dart';
import '../../widgets/app_snack.dart';
import '../../widgets/kafaf_logo.dart';
import 'admin_ui.dart';

/// Email confirmation step only, shown after normal login when the
/// device is untrusted and Supabase is linked (2 emails/hour limit).
class AdminLogin extends StatefulWidget {
  final AppStore store;
  final VoidCallback onUnlocked;
  const AdminLogin(this.store, this.onUnlocked, {super.key});
  @override State<AdminLogin> createState() => _State();
}
class _State extends State<AdminLogin> {
  final code = TextEditingController();
  bool busy = false, sent = false;
  @override void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _send());
  }
  @override void dispose() { code.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final t = Texts(widget.store.arabic);
    return Scaffold(appBar: AppBar(title: Text(t.t('login'))),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const Center(child: KafafLogo(size: 84)),
        const SizedBox(height: 16),
        AdminNote(t.t('ownerCodeHint'), icon: Icons.mark_email_read),
        const SizedBox(height: 12),
        TextField(controller: code, keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          decoration: InputDecoration(labelText: t.t('ownerCode'))),
        TextButton(onPressed: busy ? null : _send,
          child: Text(t.t('sendOwnerCode'))),
        ElevatedButton(onPressed: busy ? null : _verify,
          child: Text(t.t('enter'))),
        Text(t.t('ownerTrusted'), textAlign: TextAlign.center,
          style: const TextStyle(fontSize: AppDesign.adminFontSmall,
            color: AppColors.muted)),
      ]));
  }
  Future<void> _send() async {
    if (sent || !mounted) return;
    final t = Texts(widget.store.arabic);
    if (!widget.store.canSendOwnerCode) {
      showAppSnack(context, t.t('ownerCodeWait')); return;
    }
    setState(() => busy = true);
    final ok = await widget.store.sendOwnerCode();
    if (mounted) {
      setState(() { busy = false; sent = ok; });
      showAppSnack(context, ok ? t.t('ownerCodeSent') : t.t('errGeneric'));
    }
  }
  Future<void> _verify() async {
    setState(() => busy = true);
    final ok = await widget.store.verifyOwnerCode(code.text);
    if (!mounted) return;
    setState(() => busy = false);
    if (ok) { widget.onUnlocked(); }
    else {
      showAppSnack(context, Texts(widget.store.arabic).t('pinWrong'));
    }
  }
}
