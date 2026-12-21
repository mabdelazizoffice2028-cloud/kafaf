class Bundle {
  final String id, nameAr, nameEn, descAr, image;
  final Map<String, int> items;
  final double price, oldPrice;
  const Bundle({required this.id, required this.nameAr, required this.nameEn,
    required this.descAr, required this.items, required this.price,
    required this.oldPrice, this.image = ''});
  String name(bool ar) => ar ? nameAr : nameEn;
  double get saving => oldPrice - price;
}
