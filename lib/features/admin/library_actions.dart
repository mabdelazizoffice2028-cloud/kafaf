import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../data/models/library_image.dart';
import '../../data/services/platform_service.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_images.dart';

/// Library actions (UI flow only; state changes via store logic).
Future<bool> warnDeleteUsed(BuildContext context, AppStore store,
    List<LibraryImage> imgs) async {
  if (!imgs.any((i) => store.imageUseCount(i.id) > 0)) return true;
  final t = Texts(store.arabic);
  return await showDialog<bool>(context: context, builder: (_) =>
    AlertDialog(content: Text(t.t('deleteUsedWarn')), actions: [
      TextButton(onPressed: () => Navigator.pop(context, false),
        child: Text(t.t('cancel'))),
      ElevatedButton(onPressed: () => Navigator.pop(context, true),
        child: Text(t.t('delete'))),
    ])) ?? false;
}
Future<void> replaceLibraryPhoto(AppStore store,
    LibraryImage img) async {
  final path = await PlatformService.pickProductImage();
  if (path != null) store.replaceLibraryImage(img.id, path);
}
Future<LibraryImage?> uploadLibraryPhoto(BuildContext context,
    AppStore store, bool camera) async {
  final t = Texts(store.arabic);
  final path = await PlatformService.pickProductImage(camera: camera);
  if (path == null || !context.mounted) return null;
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
  return name == null ? null : store.addLibraryImage(name, path);
}
