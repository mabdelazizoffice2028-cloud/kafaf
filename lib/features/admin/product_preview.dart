import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_images.dart';
import '../../widgets/product_image.dart';

/// Card + detail preview before saving, photos full and uncropped.
void showProductPreview(BuildContext context, AppStore store,
    {required String name, required String desc,
    required String weight, required double price,
    required List<String> imageIds, required String url}) {
  final t = Texts(store.arabic);
  final paths = <String>[
    for (final id in imageIds)
      if ((store.libraryById(id)?.path ?? '').isNotEmpty)
        store.libraryById(id)!.path,
    if (url.isNotEmpty) url,
  ];
  showDialog(context: context, builder: (c) => AlertDialog(
    title: Text(t.t('preview')),
    content: SingleChildScrollView(child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (paths.isNotEmpty)
          ProductImage(paths.first, height: 140),
        Text(name, style: const TextStyle(
            fontSize: 18, fontWeight: FontWeight.bold)),
        Text('$weight • ${price.toInt()} ${store.currency}'),
        const Divider(),
        for (final path in paths) ProductImage(path, height: 200),
        Text(desc),
      ])),
    actions: [
      TextButton(onPressed: () => Navigator.pop(c),
          child: Text(t.t('ok'))),
    ]));
}
