import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../data/models/library_image.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_images.dart';

/// Edit name/alt/category of one library image (design only;
/// saving goes through store logic).
Future<void> showLibraryEdit(BuildContext context, AppStore store,
    LibraryImage img) async {
  final t = Texts(store.arabic);
  final name = TextEditingController(text: img.name);
  final alt = TextEditingController(text: img.alt);
  final cat = TextEditingController(text: img.category);
  final ok = await showDialog<bool>(context: context, builder: (_) =>
    AlertDialog(title: Text(t.t('renameImage')),
      content: SingleChildScrollView(child: Column(
        mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, autofocus: true,
          decoration: InputDecoration(labelText: t.t('imageName'))),
        TextField(controller: alt,
          decoration: InputDecoration(labelText: t.t('altText'))),
        TextField(controller: cat,
          decoration: InputDecoration(
              labelText: t.t('imageCategory'))),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false),
          child: Text(t.t('cancel'))),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(t.t('save'))),
      ]));
  if (ok == true && name.text.trim().isNotEmpty) {
    store.editLibraryImage(img.id, name: name.text.trim(),
        alt: alt.text.trim(), category: cat.text.trim());
  }
}
