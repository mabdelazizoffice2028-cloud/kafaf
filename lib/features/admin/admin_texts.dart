import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_settings.dart';
import '../../widgets/app_snack.dart';
import 'admin_field.dart';
/// Editable trust/story/FAQ/shipping/returns texts.
class AdminTexts extends StatefulWidget {
  final AppStore store;
  const AdminTexts(this.store, {super.key});
  @override State<AdminTexts> createState() => _State();
}
class _State extends State<AdminTexts> {
  late final s = widget.store.settings;
  late final trust = TextEditingController(text: s.trustText);
  late final story = TextEditingController(text: s.storyText);
  late final faq = TextEditingController(text: s.faqText);
  late final ship = TextEditingController(text: s.shippingText);
  late final ret = TextEditingController(text: s.returnsText);
  late final outside =
      TextEditingController(text: s.outsideEgyptText);
  late final benefits =
      TextEditingController(text: s.benefitsText);
  @override
  Widget build(BuildContext context) {
    final t = Texts(widget.store.arabic);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      adminTitle(t.t('textsTitle')),
      adminField(trust, t.t('trustText'), lines: 4),
      adminField(story, t.t('storyText'), lines: 4),
      adminField(faq, t.t('faqText'), lines: 4),
      adminField(ship, t.t('shippingText'), lines: 3),
      adminField(ret, t.t('returnsText'), lines: 3),
      adminField(outside, t.t('outsideEgyptText'), lines: 3),
      adminField(benefits, t.t('benefitsText'), lines: 6),
      ElevatedButton(onPressed: () {
        s.trustText = trust.text.trim(); s.storyText = story.text.trim();
        s.faqText = faq.text.trim(); s.shippingText = ship.text.trim();
        s.returnsText = ret.text.trim();
        s.outsideEgyptText = outside.text.trim();
        s.benefitsText = benefits.text.trim();
        widget.store.saveSettings(s);
        showAppSnack(context, t.t('saved'));
      }, child: Text(t.t('save'))),
    ]);
  }
}
