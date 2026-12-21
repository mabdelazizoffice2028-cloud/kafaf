import 'package:flutter/material.dart';
import '../../core/config/app_config.dart';
import '../../core/texts/app_texts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/texts/message_templates.dart';
import '../../data/services/whatsapp_service.dart';
import '../../data/store/store_features.dart';
import '../../data/store/app_store.dart';
import '../../widgets/product_image.dart';
import '../../widgets/rating_stars.dart';
import 'product_actions.dart';
import 'review_section.dart';
class ProductDetailScreen extends StatelessWidget {
  final AppStore store;
  final String productId;
  const ProductDetailScreen(this.store, this.productId, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    final p = store.byId(productId);
    if (p == null) return Scaffold(body: Center(child: Text(t.t('errGeneric'))));
    store.markViewed(p.id);
    final fav = store.favorites.contains(p.id);
    return Scaffold(
      appBar: AppBar(title: Text(p.name(store.arabic)), actions: [
        IconButton(icon: const Icon(Icons.share),
          tooltip: t.t('share'),
          onPressed: () => WhatsappService.share(
            Msg.shareProduct(p.nameAr, p.weight, p.price.toInt()))),
        IconButton(icon: Icon(fav ? Icons.favorite : Icons.favorite_border,
          color: fav ? AppColors.red : null),
          onPressed: () => store.toggleFav(p.id)),
      ]),
      body: ListenableBuilder(listenable: store, builder: (_, __) => ListView(
        padding: const EdgeInsets.all(16), children: [
          ClipRRect(borderRadius: BorderRadius.circular(20),
            child: ProductImage(p.image, height: 260)),
          const SizedBox(height: 14),
          Text(p.name(store.arabic), style: const TextStyle(
            fontSize: 26, fontWeight: FontWeight.bold,
            color: AppColors.brown)),
          Text(p.weight, style: const TextStyle(
            color: AppColors.muted, fontSize: 16)),
          RatingStars(p.rating),
          const SizedBox(height: 8),
          Row(children: [
            Text('${p.price.toInt()} ${AppConfig.currencyAr}',
              style: const TextStyle(fontSize: 26,
                fontWeight: FontWeight.bold, color: AppColors.oliveDark)),
            if (p.oldPrice > p.price) ...[
              const SizedBox(width: 10),
              Text('${p.oldPrice.toInt()} ${AppConfig.currencyAr}',
                style: const TextStyle(color: AppColors.muted, fontSize: 17,
                  decoration: TextDecoration.lineThrough)),
            ],
          ]),
          Text(p.stock > 0 ? t.t('inStock') : t.t('outOfStock'),
            style: TextStyle(color: p.stock > 0
              ? AppColors.olive : AppColors.danger, fontSize: 16)),
          const SizedBox(height: 12),
          Text(p.descAr, style: const TextStyle(fontSize: 17, height: 1.6)),
          const SizedBox(height: 16),
          _info(t.t('benefits'), t.t('benefitsBody')),
          _info(t.t('howMade'), t.t('howMadeBody')),
          if (p.batch.isNotEmpty) _info(t.t('batch'), p.batch),
          if (p.harvest.isNotEmpty) _info(t.t('harvest'), p.harvest),
          Card(color: AppColors.beige, child: ListTile(
            leading: const Icon(Icons.verified, color: AppColors.olive),
            title: Text(t.t('guarantee'),
              style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(t.t('guaranteeText')))),
          const SizedBox(height: 12),
          const SizedBox(height: 16),
          ProductActions(store, p),
          const SizedBox(height: 16),
          ReviewSection(store, p.id),
          const SizedBox(height: 30),
        ])));
  }
  Widget _info(String title, String body) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(
        fontSize: 19, fontWeight: FontWeight.bold, color: AppColors.brown)),
      Text(body, style: const TextStyle(fontSize: 16, height: 1.6)),
    ]));
}
