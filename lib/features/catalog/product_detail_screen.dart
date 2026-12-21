import 'package:flutter/material.dart';
import '../../core/config/app_config.dart';
import '../../core/texts/app_texts.dart';
import '../../core/theme/app_colors.dart';
import '../../data/services/whatsapp_service.dart';
import '../../data/store/app_store.dart';
import '../../widgets/product_image.dart';
import '../../widgets/rating_stars.dart';
import 'review_section.dart';
class ProductDetailScreen extends StatelessWidget {
  final AppStore store;
  final String productId;
  const ProductDetailScreen(this.store, this.productId, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    final p = store.byId(productId);
    if (p == null) return const Scaffold(body: SizedBox());
    final fav = store.favorites.contains(p.id);
    return Scaffold(
      appBar: AppBar(title: Text(p.name(store.arabic)), actions: [
        IconButton(icon: Icon(fav ? Icons.favorite : Icons.favorite_border,
          color: fav ? Colors.red : null),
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
          _info(t.t('benefits'),
            'منتج طبيعي 100% بدون إضافات أو غش، جودة عالية وسعر أقل من السوق.'),
          _info(t.t('howMade'),
            'بنختار الخام بنفسنا، والطحينة بنطحنها عندنا، والعسل بدون تغذية سكرية.'),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: p.stock <= 0 ? null : () {
              store.addToCart(p.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(t.t('added'))));
            },
            icon: const Icon(Icons.shopping_cart),
            label: Text(t.t('addToCart'))),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.whatsapp),
            onPressed: () => WhatsappService.order(
              'السلام عليكم، عايز أطلب: ${p.nameAr} ${p.weight} '
              'بسعر ${p.price.toInt()} جنيه'),
            icon: const Icon(Icons.chat),
            label: Text(t.t('whatsappOrder'))),
          TextButton(onPressed: () => WhatsappService.ask(p.nameAr),
            child: Text(t.t('askWhatsapp'))),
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
