/// Owner-controlled shop settings. Every value here is editable by the
/// admin in the dashboard; defaults live in data/seed/seed_settings.
class ShopSettings {
  String shopName, slogan, whatsapp, whatsappDisplay, email, facebook;
  String currency, trustText, storyText, faqText, shippingText;
  String returnsText, outsideEgyptText, benefitsText;
  double freeShippingOver, loyaltyRedeemValue;
  int loyaltyEarnPer, loyaltyRedeemPoints;
  bool codEnabled, transferEnabled, notifyInApp, notifyWhatsapp;
  bool supabaseNotify;
  ShopSettings({this.shopName = '', this.slogan = '',
    this.whatsapp = '', this.whatsappDisplay = '', this.email = '',
    this.facebook = '', this.currency = '', this.trustText = '',
    this.storyText = '', this.faqText = '', this.shippingText = '',
    this.returnsText = '', this.outsideEgyptText = '',
    this.benefitsText = '', this.freeShippingOver = 200,
    this.loyaltyEarnPer = 10, this.loyaltyRedeemPoints = 100,
    this.loyaltyRedeemValue = 10, this.codEnabled = true,
    this.transferEnabled = true, this.notifyInApp = true,
    this.notifyWhatsapp = true, this.supabaseNotify = true});
  Map<String, dynamic> toJson() => {
    'shopName': shopName, 'slogan': slogan, 'whatsapp': whatsapp,
    'whatsappDisplay': whatsappDisplay, 'email': email,
    'facebook': facebook, 'currency': currency, 'trustText': trustText,
    'storyText': storyText, 'faqText': faqText,
    'shippingText': shippingText, 'returnsText': returnsText,
    'outsideEgyptText': outsideEgyptText, 'benefitsText': benefitsText,
    'freeShippingOver': freeShippingOver,
    'loyaltyEarnPer': loyaltyEarnPer,
    'loyaltyRedeemPoints': loyaltyRedeemPoints,
    'loyaltyRedeemValue': loyaltyRedeemValue,
    'codEnabled': codEnabled, 'transferEnabled': transferEnabled,
    'notifyInApp': notifyInApp, 'notifyWhatsapp': notifyWhatsapp,
    'supabaseNotify': supabaseNotify};
  factory ShopSettings.fromJson(Map<String, dynamic> j) => ShopSettings(
    shopName: (j['shopName'] ?? '') as String,
    slogan: (j['slogan'] ?? '') as String,
    whatsapp: (j['whatsapp'] ?? '') as String,
    whatsappDisplay: (j['whatsappDisplay'] ?? '') as String,
    email: (j['email'] ?? '') as String,
    facebook: (j['facebook'] ?? '') as String,
    currency: (j['currency'] ?? '') as String,
    trustText: (j['trustText'] ?? '') as String,
    storyText: (j['storyText'] ?? '') as String,
    faqText: (j['faqText'] ?? '') as String,
    shippingText: (j['shippingText'] ?? '') as String,
    returnsText: (j['returnsText'] ?? '') as String,
    outsideEgyptText: (j['outsideEgyptText'] ?? '') as String,
    benefitsText: (j['benefitsText'] ?? '') as String,
    freeShippingOver: ((j['freeShippingOver'] ?? 200) as num).toDouble(),
    loyaltyEarnPer: (j['loyaltyEarnPer'] ?? 10) as int,
    loyaltyRedeemPoints: (j['loyaltyRedeemPoints'] ?? 100) as int,
    loyaltyRedeemValue: ((j['loyaltyRedeemValue'] ?? 10) as num).toDouble(),
    codEnabled: (j['codEnabled'] ?? true) as bool,
    transferEnabled: (j['transferEnabled'] ?? true) as bool,
    notifyInApp: (j['notifyInApp'] ?? true) as bool,
    notifyWhatsapp: (j['notifyWhatsapp'] ?? true) as bool,
    supabaseNotify: (j['supabaseNotify'] ?? true) as bool);
}
