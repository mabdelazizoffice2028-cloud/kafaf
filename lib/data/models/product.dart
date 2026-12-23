class Product {
  final String id, categoryId, nameAr, nameEn, descAr, weight, image;
  final String batch, harvest, imageId;
  final List<String> imageIds;
  final double price, oldPrice, rating;
  final int stock, sold;
  final bool active, featured;
  const Product({required this.id, required this.categoryId,
    required this.nameAr, required this.nameEn, required this.descAr,
    required this.weight, required this.price, this.oldPrice = 0,
    this.image = '', this.stock = 20, this.sold = 0,
    this.rating = 4.8, this.active = true, this.featured = false,
    this.batch = '', this.harvest = '', this.imageId = '',
    this.imageIds = const []});
  String name(bool ar) => ar ? nameAr : nameEn;
  Product copyWith({double? price, double? oldPrice, int? stock,
      bool? active, bool? featured, String? nameAr, String? nameEn,
      String? categoryId, String? weight, String? image, String? descAr,
      String? batch, String? harvest, String? imageId,
      List<String>? imageIds}) => Product(
    id: id, categoryId: categoryId ?? this.categoryId,
    nameAr: nameAr ?? this.nameAr, nameEn: nameEn ?? this.nameEn,
    descAr: descAr ?? this.descAr, weight: weight ?? this.weight,
    price: price ?? this.price, oldPrice: oldPrice ?? this.oldPrice,
    image: image ?? this.image, stock: stock ?? this.stock,
    sold: sold, rating: rating, active: active ?? this.active,
    featured: featured ?? this.featured, batch: batch ?? this.batch,
    harvest: harvest ?? this.harvest,
    imageId: imageId ?? this.imageId,
    imageIds: imageIds ?? this.imageIds);
  Map<String, dynamic> toJson() => {'id': id, 'categoryId': categoryId,
    'nameAr': nameAr, 'nameEn': nameEn, 'descAr': descAr, 'weight': weight,
    'price': price, 'oldPrice': oldPrice, 'image': image, 'stock': stock,
    'sold': sold, 'rating': rating, 'active': active, 'featured': featured,
    'batch': batch, 'harvest': harvest, 'imageId': imageId,
    'imageIds': imageIds};
  factory Product.fromJson(Map<String, dynamic> j) => Product(
    id: j['id'] as String, categoryId: j['categoryId'] as String,
    nameAr: j['nameAr'] as String, nameEn: (j['nameEn'] ?? '') as String,
    descAr: (j['descAr'] ?? '') as String, weight: (j['weight'] ?? '') as String,
    price: (j['price'] as num).toDouble(),
    oldPrice: ((j['oldPrice'] ?? 0) as num).toDouble(),
    image: (j['image'] ?? '') as String, stock: (j['stock'] ?? 0) as int,
    sold: (j['sold'] ?? 0) as int,
    rating: ((j['rating'] ?? 4.8) as num).toDouble(),
    active: (j['active'] ?? true) as bool,
    featured: (j['featured'] ?? false) as bool,
    batch: (j['batch'] ?? '') as String,
    harvest: (j['harvest'] ?? '') as String,
    imageId: (j['imageId'] ?? j['image_id'] ?? '') as String,
    imageIds: ((j['imageIds'] ?? []) as List).map((e) => '$e').toList());
}
