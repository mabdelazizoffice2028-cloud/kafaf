import 'package:flutter/material.dart'; import '../../core/texts/app_texts.dart';
import '../../data/models/library_image.dart'; import '../../data/store/app_store.dart';
import '../../data/store/store_images.dart'; import '../../widgets/empty_state.dart';
import 'library_actions.dart'; import 'library_edit_dialog.dart';
import 'library_tile.dart';

/// Standalone image-library section (not in the product form):
/// upload once compressed, picture + editable searchable name,
/// recalled at product creation. Mirrors Supabase product_images.
class AdminImageLibrary extends StatefulWidget {
  final AppStore store;
  const AdminImageLibrary(this.store, {super.key});
  @override State<AdminImageLibrary> createState() => _State();
}
class _State extends State<AdminImageLibrary> {
  AppStore get store => widget.store;
  Texts get t => Texts(store.arabic);
  String q = '', category = '';
  String sort = 'name';
  final selected = <String>{};
  @override
  Widget build(BuildContext context) {
    final items = store.searchLibrary(q, category, sort: sort);
    return ListView(padding: const EdgeInsets.all(14), children: [
      Text(t.t('libraryHint')),
      Text(t.t('imageCompressedNote'),
          style: const TextStyle(fontSize: 12)),
      const SizedBox(height: 10),
      TextField(onChanged: (v) => setState(() => q = v),
        decoration: InputDecoration(labelText: t.t('searchImage'),
          prefixIcon: const Icon(Icons.search))),
      const SizedBox(height: 8),
      Wrap(spacing: 6, children: [
        ChoiceChip(label: Text(t.t('allCategories')),
          selected: category.isEmpty,
          onSelected: (_) => setState(() => category = '')),
        for (final c in store.imageCategories)
          ChoiceChip(label: Text(c), selected: category == c,
            onSelected: (_) => setState(() => category = c)),
        ChoiceChip(label: Text(t.t('sortName')), selected: sort == 'name',
          onSelected: (_) => setState(() => sort = 'name')),
        ChoiceChip(label: Text(t.t('sortRecent')),
          selected: sort == 'recent',
          onSelected: (_) => setState(() => sort = 'recent')),
        ChoiceChip(label: Text(t.t('sortSize')), selected: sort == 'size',
          onSelected: (_) => setState(() => sort = 'size')),
      ]),
      const SizedBox(height: 8),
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
            label: Text('${t.t('deleteSelected')} (${selected.length})')),
      ]),
      const SizedBox(height: 8),
      if (items.isEmpty) EmptyState(t.t('libraryEmpty')),
      for (final img in items)
        Card(child: LibraryTile(store, img,
          selected: selected.contains(img.id),
          onChoose: () => _edit(img),
          onSelect: (v) => setState(() =>
              v ? selected.add(img.id) : selected.remove(img.id)),
          onEdit: () => _edit(img),
          onReplace: () => _replace(img),
          onDelete: () => _delete(img))),
    ]);
  }
  Future<void> _upload(bool camera) async {
    await uploadLibraryPhoto(context, store, camera);
    if (mounted) setState(() {});
  }
  Future<void> _edit(LibraryImage img) async {
    await showLibraryEdit(context, store, img);
    if (mounted) setState(() {});
  }
  Future<void> _replace(LibraryImage img) async {
    await replaceLibraryPhoto(store, img);
    if (mounted) setState(() {});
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
}
