import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../data/models/library_image.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_images.dart';
import '../../widgets/image_preview.dart';
import '../../widgets/product_image.dart';

/// One library row (design only): preview, usage, actions.
class LibraryTile extends StatelessWidget {
  final AppStore store;
  final LibraryImage img;
  final bool selected;
  final VoidCallback onChoose, onEdit, onReplace, onDelete;
  final ValueChanged<bool> onSelect;
  const LibraryTile(this.store, this.img, {super.key,
    required this.selected, required this.onChoose,
    required this.onEdit, required this.onReplace,
    required this.onDelete, required this.onSelect});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    final used = store.productsUsing(img.id);
    return ListTile(
      leading: InkWell(
        onTap: () => showImagePreview(context, img.path, alt: img.alt),
        child: SizedBox(width: 52, child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: ProductImage(img.path, height: 52, alt: img.alt)))),
      title: Text(img.name),
      subtitle: Text('${t.t('usedBy')} ${used.length} '
          '${t.t('productsWord')}'
          '${used.isEmpty ? '' : ': ${used.map((p) => p.nameAr).join(', ')}'}'
          '${img.category.isEmpty ? '' : ' • ${img.category}'}'
          '${img.sizeBytes > 0 ? ' • ${(img.sizeBytes / 1024).round()} KB' : ''}'),
      onTap: onChoose,
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        Checkbox(value: selected, onChanged: (v) => onSelect(v ?? false)),
        IconButton(icon: const Icon(Icons.edit),
          tooltip: t.t('renameImage'), onPressed: onEdit),
        IconButton(icon: const Icon(Icons.swap_horiz),
          tooltip: t.t('replaceImage'), onPressed: onReplace),
        IconButton(icon: const Icon(Icons.delete_outline),
          tooltip: t.t('delete'), onPressed: onDelete),
      ]));
  }
}
