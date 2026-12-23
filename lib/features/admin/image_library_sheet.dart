import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../data/models/library_image.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_images.dart';
import 'library_tile.dart';
import 'library_actions.dart';
import 'library_edit_dialog.dart';

/// Library sheet design only; logic in store_images.
Future<LibraryImage?> showImageLibrary(
    BuildContext context, AppStore store) =>
  showModalBottomSheet<LibraryImage>(context: context,
    isScrollControlled: true, builder: (_) => _Sheet(store));
class _Sheet extends StatefulWidget {
  final AppStore store; const _Sheet(this.store);
  @override State<_Sheet> createState() => _State();
}
class _State extends State<_Sheet> {
  AppStore get store => widget.store;
  Texts get t => Texts(store.arabic);
  String q = '', category = ''; bool byName = false;
  final selected = <String>{};
  @override
  Widget build(BuildContext context) {
    final items = store.searchLibrary(q, category, byName: byName);
    return SafeArea(child: Padding(padding: const EdgeInsets.all(16),
      child: Column(mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(t.t('imageLibrary'), style: const TextStyle(
            fontSize: 16, fontWeight: FontWeight.bold)),
        Text(t.t('libraryHint')), const SizedBox(height: 8),
        TextField(onChanged: (v) => setState(() => q = v),
          decoration: InputDecoration(
            labelText: t.t('searchImage'),
            prefixIcon: const Icon(Icons.search))),
        Wrap(spacing: 6, children: [
          ChoiceChip(label: Text(t.t('allCategories')),
            selected: category.isEmpty,
            onSelected: (_) => setState(() => category = '')),
          for (final c in store.imageCategories)
            ChoiceChip(label: Text(c), selected: category == c,
              onSelected: (_) => setState(() => category = c)),
          ChoiceChip(label: Text(t.t('sortRecent')),
            selected: !byName,
            onSelected: (_) => setState(() => byName = false)),
          ChoiceChip(label: Text(t.t('sortName')),
            selected: byName,
            onSelected: (_) => setState(() => byName = true)),
        ]),
        if (items.isEmpty) Text(t.t('libraryEmpty')), Flexible(child: ListView(shrinkWrap: true, children: [
          for (final img in items) LibraryTile(store, img,
            selected: selected.contains(img.id),
            onChoose: () => Navigator.pop(context, img),
            onSelect: (v) => setState(() =>
                v ? selected.add(img.id) : selected.remove(img.id)),
            onEdit: () async {
              await showLibraryEdit(context, store, img);
              if (mounted) setState(() {});
            },
            onReplace: () => _replace(img),
            onDelete: () => _delete(img)),
        ])),
        Wrap(spacing: 8, children: [
          ElevatedButton.icon(onPressed: () => _upload(false),
            icon: const Icon(Icons.attach_file),
            label: Text(t.t('uploadNew'))),
          OutlinedButton.icon(onPressed: () => _upload(true),
            icon: const Icon(Icons.photo_camera),
            label: Text(t.t('fromCamera'))),
          if (selected.isNotEmpty)
            TextButton.icon(onPressed: _deleteSelected,
              icon: const Icon(Icons.delete_outline),
              label: Text('${t.t('deleteSelected')} '
                  '(${selected.length} ${t.t('selectedWord')})')),
        ]),
      ])));
  }
  Future<void> _delete(LibraryImage img) async {
    if (await warnDeleteUsed(context, store, [img]) && mounted) {
      setState(() => store.deleteLibraryImage(img.id));
    }
  }
  Future<void> _deleteSelected() async {
    final imgs = [for (final id in selected)
      if (store.libraryById(id) != null) store.libraryById(id)!];
    if (await warnDeleteUsed(context, store, imgs) && mounted) {
      setState(() { store.deleteLibraryImages(selected);
        selected.clear(); });
    }
  }
  Future<void> _replace(LibraryImage img) async {
    await replaceLibraryPhoto(store, img);
    if (mounted) setState(() {});
  }
  Future<void> _upload(bool camera) async {
    final img = await uploadLibraryPhoto(context, store, camera);
    if (img != null && mounted) Navigator.pop(context, img);
  }
}
