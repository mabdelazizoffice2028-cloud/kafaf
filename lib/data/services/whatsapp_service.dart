import '../../core/config/app_config.dart';
import '../../core/texts/message_templates.dart';
import 'platform_service.dart';
/// WhatsApp actions only; wording lives in message_templates.
class WhatsappService {
  /// Orders go WhatsApp-direct to the owner number from settings
  /// (Mustafa 01017515919 by default), editable in admin settings.
  static void order(String message, {String? number}) =>
      PlatformService.openUrl(
        'https://wa.me/${(number == null || number.isEmpty) ? AppConfig.whatsapp : number}'
        '?text=${Uri.encodeComponent(message)}');
  static void ask(String productName) => order(Msg.ask(productName));
  static void share(String message) => PlatformService.openUrl(
      'https://wa.me/?text=${Uri.encodeComponent(message)}');
  static void toCustomer(String phone, String message) {
    var p = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (p.startsWith('0')) p = '2$p';
    PlatformService.openUrl(
        'https://wa.me/$p?text=${Uri.encodeComponent(message)}');
  }
}
