import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_images.dart';
import '../../widgets/product_image.dart';

/// Drag to reorder product photos; the first is the cover.
class ProductImageOrder extends StatelessWidget {
  final AppStore store;
  final List<String> selectedIds;
  final ValueChanged<List<String>> onChanged;
  const ProductImageOrder(this.store, this.selectedIds, this.onChanged,
      {super.key});
  @override
  Widget build(BuildContext context) {
    final t = Texts(store.arabic);
    if (selectedIds.isEmpty) return const SizedBox();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(t.t('dragOrder'), style: const TextStyle(fontSize: 12)),
      ReorderableListView(shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        onReorder: (oldI, newI) {
          final ids = [...selectedIds];
          if (newI > oldI) newI--;
          ids.insert(newI, ids.removeAt(oldI));
          onChanged(ids);
        },
        children: [
          for (var i = 0; i < selectedIds.length; i++)
            if (store.libraryById(selectedIds[i]) != null)
              ListTile(key: ValueKey(selectedIds[i]), dense: true,
                leading: SizedBox(width: 44, child: ProductImage(
                    store.libraryById(selectedIds[i])!.path, height: 36)),
                title: Text(store.libraryById(selectedIds[i])!.name),
                subtitle: i == 0 ? Text(t.t('cover')) : null,
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(icon: const Icon(Icons.delete_outline),
                    onPressed: () => onChanged(selectedIds
                        .where((e) => e != selectedIds[i]).toList())),
                  const Icon(Icons.drag_handle),
                ])),
        ]),
    ]);
  }
}
