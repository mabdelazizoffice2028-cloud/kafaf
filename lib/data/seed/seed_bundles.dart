import '../models/bundle.dart';
/// Bundle offers (data only). Prices in EGP, below buying separately.
const seedBundles = <Bundle>[
  Bundle(id: 'b1', nameAr: 'عرض البيت الطبيعي', nameEn: 'Home bundle',
    descAr: 'عسل برسيم كيلو + طحينة نصف كيلو + زيت زيتون ربع لتر',
    items: {'p2': 1, 'p5': 1, 'p7': 1}, price: 399, oldPrice: 455,
    image: 'assets/images/products_honey.jpg'),
  Bundle(id: 'b2', nameAr: 'عرض العائلة', nameEn: 'Family bundle',
    descAr: 'طحينة كيلو + عسل أسود 3 كيلو + زيت زيتون نصف لتر',
    items: {'p6': 1, 'p4': 1, 'p8': 1}, price: 519, oldPrice: 580,
    image: 'assets/images/products_oil.jpg'),
  Bundle(id: 'b3', nameAr: 'عرض السدر الفاخر', nameEn: 'Premium Sidr bundle',
    descAr: 'عسل سدر بيور خام كيلو + طحينة كيلو',
    items: {'p3': 1, 'p6': 1}, price: 599, oldPrice: 650,
    image: 'assets/images/products_honey.jpg'),
];
/// Delivery fees by governorate (EGP), editable in admin settings.
const seedDeliveryFees = <String, double>{
  'القاهرة': 50, 'الجيزة': 50, 'الإسكندرية': 60, 'أسيوط': 40,
  'المنيا': 45, 'سوهاج': 45, 'قنا': 55, 'الأقصر': 60,
  'الغربية': 55, 'المنوفية': 55, 'الشرقية': 55, 'أخرى': 70,
};
