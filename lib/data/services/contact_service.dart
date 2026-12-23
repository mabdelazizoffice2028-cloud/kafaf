import '../models/shop_settings.dart';
import 'platform_service.dart';
import 'whatsapp_service.dart';
/// Owner contact channels. Admin chooses WhatsApp, Telegram, or both
/// in the dashboard; every customer contact button goes through here.
class ContactService {
  static String telegramUrl(String raw) {
    var v = raw.trim();
    if (v.isEmpty) return '';
    if (v.startsWith('http://') || v.startsWith('https://')) return v;
    v = v.replaceFirst(RegExp(r'^t\.me/'), '');
    if (v.startsWith('@')) v = v.substring(1);
    final digits = v.replaceAll(RegExp(r'[^0-9]'), '');
    if (RegExp(r'^[+0-9 ]+$').hasMatch(v) && digits.length >= 9) {
      return 'https://t.me/+$digits';
    }
    return 'https://t.me/$v';
  }
  static void whatsapp(ShopSettings s, String message) =>
      WhatsappService.order(message, number: s.whatsapp);
  /// Telegram cannot prefill a direct chat, so copy the message first;
  /// the customer pastes it in the owner's chat. Caller tells them.
  static Future<void> telegram(ShopSettings s, String message) async {
    await PlatformService.copy(message);
    await PlatformService.openUrl(telegramUrl(s.telegram));
  }
}
