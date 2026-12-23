import 'package:flutter/material.dart';
import 'product_image.dart';

/// Full-screen zoomable preview (pinch / double-tap via viewer).
void showImagePreview(BuildContext context, String image,
    {String alt = ''}) {
  showDialog<void>(context: context, builder: (_) => Dialog(
    insetPadding: const EdgeInsets.all(12),
    child: InteractiveViewer(minScale: 1, maxScale: 5,
      child: ProductImage(image,
          height: MediaQuery.of(context).size.height * 0.7,
          alt: alt))));
}
