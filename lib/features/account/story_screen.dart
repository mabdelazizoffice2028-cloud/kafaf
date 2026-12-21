import 'package:flutter/material.dart';
import '../../core/config/app_config.dart';
import '../../core/texts/app_texts.dart';
import '../../core/theme/app_colors.dart';
import '../../data/services/platform_service.dart';
import '../../data/services/whatsapp_service.dart';
class StoryScreen extends StatelessWidget {
  final Texts t;
  const StoryScreen(this.t, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(t.t('story'))),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      ClipRRect(borderRadius: BorderRadius.circular(20),
        child: Image.asset('assets/images/products_honey.jpg',
          height: 220, fit: BoxFit.cover)),
      const SizedBox(height: 16),
      const Text('كفاف.. خير الطبيعة بين يديك', style: TextStyle(
        fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.brown)),
      const SizedBox(height: 10),
      const Text(
        'إحنا في كفاف بنركز على الحاجات الطبيعية بس: عسل طبيعي، '
        'زيوت طبيعية، وطحينة قوية بنطحنها بنفسنا. '
        'ما بنجيبش حاجات مغشوشة، وبنكره المغشوش، '
        'وبنبيع بسعر أقل من السعر الطبيعي بره عشان الخير يوصل لكل بيت.',
        style: TextStyle(fontSize: 18, height: 1.8)),
      const SizedBox(height: 16),
      for (final x in [t.t('trust1'), t.t('trust2'), t.t('trust3'),
          t.t('trust4')])
        ListTile(leading: const Icon(Icons.verified, color: AppColors.olive),
          title: Text(x, style: const TextStyle(fontSize: 17))),
      const SizedBox(height: 12),
      ElevatedButton.icon(
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.whatsapp),
        onPressed: () => WhatsappService.order('السلام عليكم، عايز أستفسر عن منتجات كفاف'),
        icon: const Icon(Icons.chat),
        label: Text('${t.t('whatsappOrder')} ${AppConfig.whatsappDisplay}')),
      TextButton(onPressed: () => PlatformService.openUrl(AppConfig.facebook),
        child: const Text('facebook.com/Kafaf.food')),
      if (AppConfig.supportEmail.isNotEmpty)
        TextButton(onPressed: () =>
          PlatformService.openUrl('mailto:${AppConfig.supportEmail}'),
          child: Text(AppConfig.supportEmail)),
    ]));
}
