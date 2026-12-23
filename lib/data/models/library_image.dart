/// One named image in the owner's library. Uploaded once, reused by
/// many products/sizes via Product.imageId, so no duplicate uploads
/// and no wasted storage/quota. Maps 1:1 to the future Supabase table
/// product_images(id, name, path) — see docs/supabase_product_images.sql.
class LibraryImage {
  final String id;
  final String name;
  final String path; // local file path now, storage URL after Supabase
  final String alt, category, hash;
  final int createdAt, sizeBytes;
  const LibraryImage({required this.id, required this.name,
    required this.path, this.alt = '', this.category = '',
    this.hash = '', this.createdAt = 0, this.sizeBytes = 0});
  LibraryImage copyWith({String? name, String? path, String? alt,
      String? category, String? hash, int? sizeBytes}) => LibraryImage(
    id: id, name: name ?? this.name, path: path ?? this.path,
    alt: alt ?? this.alt, category: category ?? this.category,
    hash: hash ?? this.hash, createdAt: createdAt,
    sizeBytes: sizeBytes ?? this.sizeBytes);
  Map<String, dynamic> toJson() => {'id': id, 'name': name,
    'path': path, 'alt': alt, 'category': category, 'hash': hash,
    'createdAt': createdAt, 'sizeBytes': sizeBytes};
  factory LibraryImage.fromJson(Map<String, dynamic> j) => LibraryImage(
    id: j['id'] as String, name: (j['name'] ?? '') as String,
    path: (j['path'] ?? j['url'] ?? '') as String,
    alt: (j['alt'] ?? '') as String,
    category: (j['category'] ?? '') as String,
    hash: (j['hash'] ?? '') as String,
    createdAt: ((j['createdAt'] ?? 0) as num).toInt(),
    sizeBytes: ((j['sizeBytes'] ?? 0) as num).toInt());
}
