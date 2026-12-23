import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../data/services/platform_service.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_images.dart';
import '../../widgets/product_image.dart';
import 'admin_field.dart';
import 'product_image_order.dart';

/// Product photos: choose from a dropdown of the image library
/// (picture + name together), more than one per product, upload
/// new ones compressed into the library, URL optional only.
/// At least one photo is required to save (checked in the form).
class ProductImageField extends StatelessWidget {
  final AppStore store;
  final List<String> selectedIds;
  final TextEditingController url;
  final ValueChanged<List<String>> onChanged;
  const ProductImageField(this.store, {super.key,
    required this.selectedIds, required this.url,
    required this.onChanged});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    final library = store.searchLibrary('', '', byName: true);
    return Column(crossAxisAlignment: CrossAxisAlignment.start,
      children: [
      Text(t.t('chooseFromLibrary'),
          style: const TextStyle(fontWeight: FontWeight.bold)),
      DropdownButton<String>(isExpanded: true, value: null,
        hint: Text(t.t('chooseImage')),
        items: [for (final img in library)
          DropdownMenuItem(value: img.id, child: Row(children: [
            SizedBox(width: 44,
                child: ProductImage(img.path, height: 36, alt: img.alt)),
            const SizedBox(width: 10),
            Expanded(child: Text(img.name,
                overflow: TextOverflow.ellipsis)),
            if (selectedIds.contains(img.id))
              const Icon(Icons.check_circle, size: 18),
          ]))],
        onChanged: (id) {
          if (id == null || selectedIds.contains(id)) return;
          final max = store.settings.maxProductImages;
          if (max > 0 && selectedIds.length >= max) return;
          onChanged([...selectedIds, id]);
        }),
      if (library.isEmpty) Text(t.t('libraryEmpty')),
      const SizedBox(height: 8),
      ProductImageOrder(store, selectedIds, onChanged),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: [
        ElevatedButton.icon(onPressed: () => _attach(context, false),
          icon: const Icon(Icons.attach_file),
          label: Text(t.t('attachImage'))),
        OutlinedButton.icon(onPressed: () => _attach(context, true),
          icon: const Icon(Icons.photo_camera),
          label: Text(t.t('fromCamera'))),
      ]),
      const SizedBox(height: 8),
      adminField(url, t.t('imageUrl')),
      Text(t.t('imageCompressedNote'),
          style: const TextStyle(fontSize: 12)),
      Text(t.t('needOneImage'), style: const TextStyle(fontSize: 12)),
    ]);
  }
  Future<void> _attach(BuildContext context, bool camera) async {
    final t = Texts(store.arabic);
    final path = await PlatformService.pickProductImage(camera: camera);
    if (path == null || !context.mounted) return;
    final c = TextEditingController();
    final name = await showDialog<String>(context: context,
      builder: (_) => AlertDialog(title: Text(t.t('imageName')),
        content: TextField(controller: c, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
            child: Text(t.t('cancel'))),
          ElevatedButton(onPressed: () => Navigator.pop(context,
              c.text.trim().isEmpty ? null : c.text.trim()),
            child: Text(t.t('save'))),
        ]));
    if (name == null) return;
    final img = store.addLibraryImage(name, path);
    if (!selectedIds.contains(img.id)) {
      onChanged([...selectedIds, img.id]);
    }
  }
}
