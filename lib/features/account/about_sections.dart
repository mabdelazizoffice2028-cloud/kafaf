import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../core/texts/message_templates.dart';
import '../../core/theme/app_colors.dart';
import '../../data/services/platform_service.dart';
import '../../data/services/whatsapp_service.dart';
import '../../data/store/app_store.dart';
import '../info/info_screen.dart';
import 'benefits_screen.dart';
/// About-Kafaf sections: natural/grinding/shipping/COD/outside
/// Egypt/contact + FAQ/returns links. Texts from owner settings.
class AboutSections extends StatelessWidget {
  final AppStore store;
  const AboutSections(this.store, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic), s = store.settings;
    return Column(crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sec(t.t('whyNatural'), t.t('benefitsBody')),
        _sec(t.t('grinding'), t.t('howMadeBody')),
        _sec(t.t('shippingCod'),
          '${s.shippingText.isEmpty ? t.t('shippingBody') : s.shippingText}'
          '\n${t.t('feeRangeNote')}'),
        if (s.outsideEgyptText.isNotEmpty)
          Card(color: AppColors.beige, child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.t('outsideEgypt'), style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold)),
                Text(s.outsideEgyptText,
                  style: const TextStyle(fontSize: 16, height: 1.6)),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.whatsapp,
                    minimumSize: const Size(0, 48)),
                  onPressed: () => WhatsappService.order(
                    Msg.outsideEgypt(), number: s.whatsapp),
                  icon: const Icon(Icons.chat),
                  label: Text(t.t('contactAdminWa'))),
              ]))),
        Card(child: ListTile(
          leading: const Icon(Icons.spa, color: AppColors.olive),
          title: Text(t.t('productBenefits'),
            style: const TextStyle(fontSize: 17,
              fontWeight: FontWeight.bold)),
          subtitle: Text(t.t('benefitsIntro')),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => BenefitsScreen(store))))),
        const SizedBox(height: 12),
        Text(t.t('contactUs'), style: const TextStyle(
          fontSize: 20, fontWeight: FontWeight.bold,
          color: AppColors.brown)),
        ListTile(leading: const Icon(Icons.chat,
            color: AppColors.whatsapp),
          title: Text(s.whatsappDisplay),
          onTap: () => WhatsappService.order(Msg.storyAsk(),
            number: s.whatsapp)),
        if (s.facebook.isNotEmpty)
          ListTile(leading: const Icon(Icons.facebook),
            title: Text(s.facebook, overflow: TextOverflow.ellipsis),
            onTap: () => PlatformService.openUrl(s.facebook)),
        if (s.email.isNotEmpty)
          ListTile(leading: const Icon(Icons.email),
            title: Text(s.email, overflow: TextOverflow.ellipsis),
            onTap: () => PlatformService.openUrl('mailto:${s.email}')),
        ListTile(leading: const Icon(Icons.help_outline),
          title: Text(t.t('faq')),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => InfoScreen(t, 'faq', 'faqBody',
              bodyOverride: s.faqText)))),
        ListTile(leading: const Icon(Icons.assignment_return),
          title: Text(t.t('returns')),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => InfoScreen(t, 'returns', 'returnsBody',
              bodyOverride: s.returnsText)))),
      ]);
  }
  Widget _sec(String title, String body) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 20,
          fontWeight: FontWeight.bold, color: AppColors.brown)),
        Text(body, style: const TextStyle(fontSize: 17, height: 1.7)),
      ]));
}
