import 'package:flutter/material.dart';
import '../core/texts/app_texts.dart';
import '../core/theme/app_colors.dart';
import '../data/models/product.dart';
import '../data/store/app_store.dart';
import '../data/store/store_images.dart';
import 'product_image.dart';
import 'rating_stars.dart';
import '../data/store/store_cart.dart';
class ProductCard extends StatelessWidget {
  final Product product;
  final AppStore store;
  final VoidCallback onTap;
  const ProductCard(this.product, this.store, this.onTap, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    final p = product;
    return Card(child: InkWell(
      borderRadius: BorderRadius.circular(18), onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ClipRRect(borderRadius: const BorderRadius.vertical(
            top: Radius.circular(18)),
          child: Stack(children: [
            ProductImage(store.imageFor(p), height: 120),
            if (store.settings.showDiscountBadge &&
                p.oldPrice > p.price && p.oldPrice > 0)
              PositionedDirectional(top: 8, start: 8, child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: AppColors.danger,
                  borderRadius: BorderRadius.circular(20)),
                child: Text(
                  '-${((1 - p.price / p.oldPrice) * 100).round()}%',
                  style: const TextStyle(color: AppColors.white,
                    fontWeight: FontWeight.bold, fontSize: 13)))),
          ])),
        Padding(padding: const EdgeInsets.all(10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(p.name(store.arabic), maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 16,
                  fontWeight: FontWeight.bold, color: AppColors.brown)),
              Text(store.settings.showLowStock && p.stock > 0 && p.stock <= 5
                  ? '${p.weight} • ${t.t('onlyLeft')} (${p.stock})'
                  : p.weight,
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13,
                  color: store.settings.showLowStock && p.stock > 0 && p.stock <= 5
                      ? AppColors.danger : AppColors.muted)),
              RatingStars(p.rating),
              const SizedBox(height: 6),
              Wrap(spacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                Text('${p.price.toInt()} ${store.currency}',
                  style: const TextStyle(fontSize: 17,
                    fontWeight: FontWeight.bold, color: AppColors.oliveDark)),
                if (p.oldPrice > p.price) ...[
                  const SizedBox(width: 6),
                  Text('${p.oldPrice.toInt()}', style: const TextStyle(
                    color: AppColors.muted,
                    decoration: TextDecoration.lineThrough)),
                ],
                _AddButton(p, store, t),
              ]),
              if (p.stock <= 0)
                Text(t.t('outOfStock'),
                  style: const TextStyle(color: AppColors.danger)),
            ])),
      ])));
  }
}
class _AddButton extends StatefulWidget {
  final Product p; final AppStore store; final Texts t;
  const _AddButton(this.p, this.store, this.t);
  @override State<_AddButton> createState() => _AddButtonState();
}
class _AddButtonState extends State<_AddButton> {
  double scale = 1;
  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: scale, duration: const Duration(milliseconds: 180),
    child: IconButton.filled(
      style: IconButton.styleFrom(backgroundColor: AppColors.gold),
      icon: const Icon(Icons.add, color: AppColors.white),
      onPressed: widget.p.stock <= 0 ? null : () async {
        setState(() => scale = 1.35);
        widget.store.addToCart(widget.p.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.t.t('added')),
            duration: const Duration(seconds: 1)));
        await Future.delayed(const Duration(milliseconds: 200));
        if (mounted) setState(() => scale = 1);
      }));
}
