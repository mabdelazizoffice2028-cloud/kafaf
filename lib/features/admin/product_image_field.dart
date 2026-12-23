import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../data/models/library_image.dart';
import '../../data/services/platform_service.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_images.dart';
import '../../widgets/product_image.dart';
import 'admin_field.dart';
import 'image_library_sheet.dart';

/// Product photo: attach from gallery/camera (saved once into the
/// named library), choose an existing library image, or paste a URL.
class ProductImageField extends StatelessWidget {
  final AppStore store;
  final String imagePath;
  final TextEditingController url;
  final ValueChanged<LibraryImage> onPicked;
  final VoidCallback onRemove;
  const ProductImageField(this.store, {super.key,
    required this.imagePath, required this.url,
    required this.onPicked, required this.onRemove});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    return Column(crossAxisAlignment: CrossAxisAlignment.start,
      children: [
      if (imagePath.isNotEmpty)
        ClipRRect(borderRadius: BorderRadius.circular(14),
          child: ProductImage(imagePath, height: 180)),
      const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 8, children: [
        ElevatedButton.icon(
          onPressed: () => _attach(context, false),
          icon: const Icon(Icons.attach_file),
          label: Text(t.t('attachImage'))),
        OutlinedButton.icon(
          onPressed: () => _attach(context, true),
          icon: const Icon(Icons.photo_camera),
          label: Text(t.t('fromCamera'))),
        OutlinedButton.icon(
          onPressed: () async {
            final img = await showImageLibrary(context, store);
            if (img != null) onPicked(img);
          },
          icon: const Icon(Icons.photo_library),
          label: Text(t.t('chooseFromLibrary'))),
        if (imagePath.isNotEmpty)
          TextButton.icon(onPressed: onRemove,
            icon: const Icon(Icons.delete_outline),
            label: Text(t.t('removeImage'))),
      ]),
      const SizedBox(height: 8),
      adminField(url, t.t('imageUrl')),
    ]);
  }
  Future<void> _attach(BuildContext context, bool camera) async {
    final t = Texts(store.arabic);
    final path = await PlatformService.pickProductImage(camera: camera);
    if (path == null || !context.mounted) return; // cancelled
    final c = TextEditingController();
    final name = await showDialog<String>(context: context,
      builder: (_) => AlertDialog(title: Text(t.t('imageName')),
        content: TextField(controller: c, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
            child: Text(t.t('cancel'))),
          ElevatedButton(
            onPressed: () => Navigator.pop(context,
                c.text.trim().isEmpty ? null : c.text.trim()),
            child: Text(t.t('save'))),
        ]));
    if (name != null) onPicked(store.addLibraryImage(name, path));
  }
}
