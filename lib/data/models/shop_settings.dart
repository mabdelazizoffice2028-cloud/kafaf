/// Owner-controlled shop settings. Every value here is editable by the
/// admin in the dashboard; defaults live in data/seed/seed_settings.
class ShopSettings {
  String shopName, slogan, whatsapp, whatsappDisplay, email, facebook;
  String telegram, telegramDisplay, contactMode, callPhone;
  String instagram, website, address, workingHours, announcement;
  bool storeOpen, announcementOn, showContactFab;
  bool showDiscountBadge, showLowStock; double minOrder;
  int maxProductImages; double lowStockThreshold;
  String currency, trustText, storyText, faqText, shippingText;
  String returnsText, outsideEgyptText, benefitsText;
  double freeShippingOver, loyaltyRedeemValue;
  int loyaltyEarnPer, loyaltyRedeemPoints;
  bool codEnabled, transferEnabled, notifyInApp, notifyWhatsapp;
  bool supabaseNotify;
  ShopSettings({this.shopName = '', this.slogan = '',
    this.whatsapp = '', this.whatsappDisplay = '', this.email = '',
    this.facebook = '', this.telegram = '', this.telegramDisplay = '',
    this.contactMode = 'both', this.callPhone = '', this.instagram = '',
    this.website = '', this.address = '', this.workingHours = '',
    this.announcement = '', this.storeOpen = true,
    this.announcementOn = false, this.showContactFab = true,
    this.showDiscountBadge = false, this.showLowStock = false,
    this.minOrder = 0, this.maxProductImages = 0,
    this.lowStockThreshold = 0, this.currency = '', this.trustText = '',
    this.storyText = '', this.faqText = '', this.shippingText = '',
    this.returnsText = '', this.outsideEgyptText = '',
    this.benefitsText = '', this.freeShippingOver = 200,
    this.loyaltyEarnPer = 10, this.loyaltyRedeemPoints = 100,
    this.loyaltyRedeemValue = 10, this.codEnabled = true,
    this.transferEnabled = true, this.notifyInApp = true,
    this.notifyWhatsapp = true, this.supabaseNotify = true});
  bool get useWhatsapp => contactMode != 'telegram' && whatsapp.isNotEmpty;
  bool get useTelegram => contactMode != 'whatsapp' && telegram.isNotEmpty;
  Map<String, dynamic> toJson() => {
    'shopName': shopName, 'slogan': slogan, 'whatsapp': whatsapp,
    'whatsappDisplay': whatsappDisplay, 'email': email,
    'facebook': facebook, 'telegram': telegram,
    'telegramDisplay': telegramDisplay, 'contactMode': contactMode,
    'callPhone': callPhone, 'instagram': instagram, 'website': website,
    'address': address, 'workingHours': workingHours,
    'announcement': announcement, 'storeOpen': storeOpen,
    'announcementOn': announcementOn, 'showContactFab': showContactFab,
    'showDiscountBadge': showDiscountBadge, 'showLowStock': showLowStock,
    'minOrder': minOrder, 'maxProductImages': maxProductImages,
    'lowStockThreshold': lowStockThreshold,
    'currency': currency, 'trustText': trustText,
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
    telegram: (j['telegram'] ?? '') as String,
    telegramDisplay: (j['telegramDisplay'] ?? '') as String,
    contactMode: (j['contactMode'] ?? 'both') as String,
    callPhone: (j['callPhone'] ?? '') as String,
    instagram: (j['instagram'] ?? '') as String,
    website: (j['website'] ?? '') as String,
    address: (j['address'] ?? '') as String,
    workingHours: (j['workingHours'] ?? '') as String,
    announcement: (j['announcement'] ?? '') as String,
    storeOpen: (j['storeOpen'] ?? true) as bool,
    announcementOn: (j['announcementOn'] ?? false) as bool,
    showContactFab: (j['showContactFab'] ?? true) as bool,
    showDiscountBadge: (j['showDiscountBadge'] ?? false) as bool,
    showLowStock: (j['showLowStock'] ?? false) as bool,
    minOrder: ((j['minOrder'] ?? 0) as num).toDouble(),
    maxProductImages: ((j['maxProductImages'] ?? 0) as num).toInt(),
    lowStockThreshold: ((j['lowStockThreshold'] ?? 0) as num).toDouble(),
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
