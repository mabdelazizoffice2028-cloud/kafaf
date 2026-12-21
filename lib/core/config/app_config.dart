/// Central configuration. Fill Kafaf's own email + Supabase here only.
class AppConfig {
  static const appNameAr = 'كفاف';
  static const appNameEn = 'Kafaf';
  static const sloganAr = 'خير الطبيعة بين يديك';
  static const whatsapp = '201017515919';
  static const whatsappDisplay = '01017515919';
  static const facebook = 'https://facebook.com/Kafaf.food';
  static const supportEmail = ''; // Kafaf's own email, fill later.
  static const supabaseUrl = ''; // e.g. https://xxxx.supabase.co
  static const supabasePublishableKey = '';
  static const currencyAr = 'جنيه';
  static const freeShippingOver = 200;
  static const shippingFee = 50;
  static const defaultAdminPin = '1234';
  static bool get supabaseReady =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;
}
