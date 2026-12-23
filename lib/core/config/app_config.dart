/// Central defaults only; owner edits live values in admin settings
/// (persisted ShopSettings). Orders WhatsApp: Mustafa 01017515919.
/// Customer account = phone + password only, NO SMS/OTP verification.
class AppConfig {
  static const appNameAr = 'كفاف';
  static const appNameEn = 'Kafaf';
  static const sloganAr = 'خير الطبيعة بين يديك';
  static const logoAsset = 'assets/images/kafaf_logo.png';
  static const whatsapp = '201017515919';
  static const whatsappDisplay = '01017515919';
  static const facebook = 'https://facebook.com/Kafaf.food';
  static const supportEmail = 'kafaf.official.food@gmail.com';
  static const ownerLoginEmail = 'kafaf.official.food@gmail.com';
  static const supabaseUrl = ''; // e.g. https://xxxx.supabase.co
  static const supabasePublishableKey = '';
  static const currencyAr = 'جنيه';
  static const freeShippingOver = 200;
  static const shippingFee = 50;
  static const defaultAdminPin = '1234';
  // Customer accounts are local (salted hash) until Supabase Auth is
  // filled above; owner PIN stays separate from customer accounts.
  static bool get supabaseReady =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;
}
