import 'package:flutter/material.dart';
import '../../data/models/product.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_images.dart';
import '../../widgets/image_preview.dart';
import '../../widgets/product_image.dart';

/// Customer gallery: main photo (tap = zoom) + thumbnails of other
/// photos from the same category when available. Cached thumbs,
/// clear placeholder, no broken-image icons.
class ProductGallery extends StatefulWidget {
  final AppStore store;
  final Product product;
  const ProductGallery(this.store, this.product, {super.key});
  @override State<ProductGallery> createState() => _State();
}
class _State extends State<ProductGallery> {
  String? chosen;
  @override
  Widget build(BuildContext context) {
    final store = widget.store, p = widget.product;
    final main = chosen ?? store.imageFor(p);
    final others = <String>{
      for (final o in store.products)
        if (o.categoryId == p.categoryId &&
            store.imageFor(o).isNotEmpty &&
            store.imageFor(o) != store.imageFor(p))
          store.imageFor(o),
    }.take(6).toList();
    return Column(children: [
      InkWell(
        onTap: main.isEmpty
            ? null
            : () => showImagePreview(context, main,
                alt: store.altFor(p)),
        child: ClipRRect(borderRadius: BorderRadius.circular(20),
          child: ProductImage(main, height: 260,
              alt: store.altFor(p)))),
      if (others.isNotEmpty) ...[
        const SizedBox(height: 8),
        SizedBox(height: 64, child: ListView(
          scrollDirection: Axis.horizontal, children: [
          for (final img in [store.imageFor(p), ...others])
            Padding(padding: const EdgeInsetsDirectional.only(end: 8),
              child: InkWell(
                onTap: () => setState(() => chosen = img),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(width: 64,
                    child: ProductImage(img, height: 64))))),
        ])),
      ],
    ]);
  }
}
