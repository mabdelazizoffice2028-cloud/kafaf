class Category {
  final String id, nameAr, nameEn, icon;
  const Category(this.id, this.nameAr, this.nameEn, this.icon);
  String name(bool ar) => ar ? nameAr : nameEn;
}
const seedCategories = <Category>[
  Category('white_honey', 'عسل أبيض', 'White honey', '🍯'),
  Category('black_honey', 'عسل أسود', 'Black honey', '🫙'),
  Category('tahini', 'طحينة', 'Tahini', '🥜'),
  Category('olive_oil', 'زيت زيتون', 'Olive oil', '🫒'),
  Category('oils', 'زيوت طبيعية', 'Natural oils', '🌿'),
];
