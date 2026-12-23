import '../models/library_image.dart';
import '../models/product.dart';
import '../services/image_file_service.dart';
import 'app_store.dart';
import 'store_persistence.dart';
import 'store_sync.dart';

/// Named image library state/logic only (no UI, texts or colours).
/// Same photo (by content fingerprint) is never stored twice.
extension StoreImages on AppStore {
  LibraryImage? libraryById(String id) {
    for (final i in imageLibrary) { if (i.id == id) return i; }
    return null;
  }
  String imageFor(Product p) =>
      libraryById(p.imageId)?.path ?? p.image;
  String altFor(Product p) =>
      libraryById(p.imageId)?.alt ?? '';
  List<Product> productsUsing(String id) =>
      products.where((p) => p.imageId == id).toList();
  int imageUseCount(String id) => productsUsing(id).length;
  List<String> get imageCategories => {
        for (final i in imageLibrary)
          if (i.category.trim().isNotEmpty) i.category.trim()
      }.toList()..sort();
  List<LibraryImage> searchLibrary(String q, String category,
      {bool byName = false}) {
    final needle = q.trim().toLowerCase();
    final out = imageLibrary.where((i) =>
        (category.isEmpty || i.category == category) &&
        (needle.isEmpty ||
            '${i.name} ${i.category} ${i.alt}'
                .toLowerCase().contains(needle))).toList();
    out.sort(byName
        ? (a, b) => a.name.compareTo(b.name)
        : (a, b) => b.createdAt.compareTo(a.createdAt));
    return out;
  }
  LibraryImage addLibraryImage(String name, String path,
      {String alt = '', String category = ''}) {
    final hash = ImageFileService.fingerprint(path);
    for (final i in imageLibrary) {
      if (path.isNotEmpty && i.path == path) return i;
      if (hash.isNotEmpty && i.hash == hash) return i; // duplicate
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    final img = LibraryImage(id: 'img$now', name: name.trim(),
        path: path, alt: alt.trim(), category: category.trim(),
        hash: hash, createdAt: now);
    imageLibrary = [...imageLibrary, img];
    enqueueSync('product_image', {'id': img.id, 'name': img.name});
    refresh(); persist();
    return img;
  }
  void editLibraryImage(String id,
      {String? name, String? alt, String? category}) {
    imageLibrary = [for (final i in imageLibrary)
      i.id == id
          ? i.copyWith(name: name, alt: alt, category: category)
          : i];
    refresh(); persist();
  }
  /// Replace the photo file, keeping id/name and every product link.
  void replaceLibraryImage(String id, String path) {
    imageLibrary = [for (final i in imageLibrary)
      i.id == id
          ? i.copyWith(path: path,
              hash: ImageFileService.fingerprint(path))
          : i];
    products = [for (final p in products)
      p.imageId == id ? p.copyWith(image: path) : p];
    refresh(); persist();
  }
  void deleteLibraryImage(String id) {
    imageLibrary = imageLibrary.where((i) => i.id != id).toList();
    products = [for (final p in products)
      p.imageId == id ? p.copyWith(imageId: '') : p];
    refresh(); persist();
  }
  void deleteLibraryImages(Set<String> ids) {
    for (final id in ids) { deleteLibraryImage(id); }
  }
}
