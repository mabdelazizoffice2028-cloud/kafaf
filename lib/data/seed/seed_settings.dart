import '../models/delivery_zone.dart';
import '../models/shop_settings.dart';
/// Default settings/zones only. The admin edits every value in the
/// dashboard; nothing here is fixed in the app.
ShopSettings seedSettings() => ShopSettings(
  shopName: 'كفاف', slogan: 'خير الطبيعة بين يديك',
  whatsapp: '201017515919', whatsappDisplay: '01017515919',
  email: 'kafaf.official.food@gmail.com',
  facebook: 'https://facebook.com/Kafaf.food', currency: 'جنيه',
  trustText: 'طبيعي 100%\nبدون تغذية سكرية\nطحينة مطحونة عندنا\nسعر أقل من السوق',
  storyText: 'أنا بعمل منتج طبيعي 100%: عسل طبيعي وزيوت طبيعية وطحينة بطحنها بنفسي. بكره المغشوش، ومش بجيب حاجة مغشوشة، وببيع بسعر أقل من السعر الطبيعي بره.',
  faqText: 'المنتجات طبيعية 100%؟ أيوه، عسل بدون تغذية سكرية وطحينة سمسم صافي بنطحنها بنفسنا.\nالدفع إزاي؟ كاش عند الاستلام أو تحويل.\nالطلب يوصل إزاي؟ توصيل حسب المكان أو استلام من نقطة في ديروط.',
  shippingText: 'رسوم الشحن تختلف حسب المكان. دشلوط وديروط والاستلام من ديروط برسوم ثابتة، وباقي المحافظات رسومها تقريبية في مدى يحدده صاحب المتجر، والتكلفة النهائية تتأكد معاك واتساب قبل الشحن وتدفع عند الاستلام.',
  returnsText: 'لو وصلك منتج فيه مشكلة كلمنا واتساب وهنحلها معاك على طول.',
  outsideEgyptText: 'التوصيل داخل مصر فقط. لو انت خارج مصر تواصل مع الأدمن واتساب مباشرة ونتفق معاك على الشحن والسعر.');
List<DeliveryZone> seedZones() => [
  DeliveryZone(id: 'dashlut', name: 'قرية دشلوط — توصيل للبيت', fee: 0),
  DeliveryZone(id: 'dayrut_home', name: 'مركز ديروط — توصيل للبيت', fee: 20),
  DeliveryZone(id: 'dayrut_pickup', name: 'استلام من ديروط', fee: 0,
    isPickup: true, pickupPlace: 'مكان في ديروط يحدده صاحب المتجر',
    note: 'الطلب يترك في مكان في ديروط وتستلمه بنفسك'),
  DeliveryZone(id: 'asyut', name: 'أسيوط', fee: 40, feeMin: 30, feeMax: 50),
  DeliveryZone(id: 'minya', name: 'المنيا', fee: 45, feeMin: 35, feeMax: 55),
  DeliveryZone(id: 'sohag', name: 'سوهاج', fee: 45, feeMin: 35, feeMax: 55),
  DeliveryZone(id: 'cairo', name: 'القاهرة', fee: 50, feeMin: 40, feeMax: 70),
  DeliveryZone(id: 'giza', name: 'الجيزة', fee: 50, feeMin: 40, feeMax: 70),
  DeliveryZone(id: 'alex', name: 'الإسكندرية', fee: 60, feeMin: 50, feeMax: 80),
  DeliveryZone(id: 'other', name: 'محافظات أخرى', fee: 70, feeMin: 50, feeMax: 90),
];
