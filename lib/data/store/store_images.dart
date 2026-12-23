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
  String imageFor(Product p) => libraryById(p.imageId)?.path ?? p.image;
  /// All photos of one product: library choices in order, then
  /// its direct image/URL if not already among them.
  List<String> imagesFor(Product p) {
    final out = <String>[];
    for (final id in [p.imageId, ...p.imageIds]) {
      final path = libraryById(id)?.path ?? '';
      if (path.isNotEmpty && !out.contains(path)) out.add(path);
    }
    if (p.image.isNotEmpty && !out.contains(p.image)) out.add(p.image);
    return out;
  }
  String altFor(Product p) => libraryById(p.imageId)?.alt ?? '';
  List<Product> productsUsing(String id) => products.where((p) => p.imageId == id).toList();
  int imageUseCount(String id) => productsUsing(id).length;
  List<String> get imageCategories => {
        for (final i in imageLibrary) if (i.category.trim().isNotEmpty) i.category.trim()
      }.toList()..sort();
  /// sort: 'recent' (date), 'name', or 'size' (largest first).
  List<LibraryImage> searchLibrary(String q, String category, {bool byName = false, String sort = ''}) {
    final needle = q.trim().toLowerCase();
    final out = imageLibrary.where((i) => (category.isEmpty || i.category == category) && (needle.isEmpty ||
            '${i.name} ${i.category} ${i.alt}' .toLowerCase().contains(needle))).toList();
    final mode = sort.isNotEmpty ? sort : (byName ? 'name' : 'recent');
    out.sort(mode == 'name' ? (a, b) => a.name.compareTo(b.name) : mode == 'size'
            ? (a, b) => b.sizeBytes.compareTo(a.sizeBytes) : (a, b) => b.createdAt.compareTo(a.createdAt));
    return out;
  }
  LibraryImage addLibraryImage(String name, String path, {String alt = '', String category = ''}) {
    final hash = ImageFileService.fingerprint(path);
    for (final i in imageLibrary) {
      if (path.isNotEmpty && i.path == path) return i;
      if (hash.isNotEmpty && i.hash == hash) return i; // duplicate
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    final img = LibraryImage(id: 'img$now', name: name.trim(), path: path, alt: alt.trim(), category: category.trim(),
        hash: hash, createdAt: now, sizeBytes: ImageFileService.sizeOf(path));
    imageLibrary = [...imageLibrary, img];
    enqueueSync('product_image', {'id': img.id, 'name': img.name, 'category': img.category, 'alt_text': img.alt});
    refresh(); persist();
    return img;
  }
  void editLibraryImage(String id, {String? name, String? alt, String? category}) {
    imageLibrary = [for (final i in imageLibrary) i.id == id ? i.copyWith(name: name, alt: alt, category: category)
          : i];
    enqueueSync('product_image', {'id': id, 'name': libraryById(id)?.name ?? '',
        'category': libraryById(id)?.category ?? '', 'alt_text': libraryById(id)?.alt ?? ''});
    refresh(); persist();
  }
  /// Replace the photo file, keeping id/name and every product link.
  void replaceLibraryImage(String id, String path) {
    imageLibrary = [for (final i in imageLibrary) i.id == id ? i.copyWith(path: path,
              hash: ImageFileService.fingerprint(path), sizeBytes: ImageFileService.sizeOf(path)) : i];
    products = [for (final p in products) p.imageId == id ? p.copyWith(image: path) : p];
    refresh(); persist();
  }
  void deleteLibraryImage(String id) {
    imageLibrary = imageLibrary.where((i) => i.id != id).toList();
    products = [for (final p in products) p.imageId == id ? p.copyWith(imageId: '') : p];
    refresh(); persist();
  }
  void deleteLibraryImages(Set<String> ids) {
    for (final id in ids) { deleteLibraryImage(id); }
  }
}
