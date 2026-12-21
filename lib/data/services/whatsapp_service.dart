import '../../core/config/app_config.dart';
import '../../core/texts/message_templates.dart';
import 'platform_service.dart';
/// WhatsApp actions only; wording lives in message_templates.
class WhatsappService {
  static void order(String message) => PlatformService.openUrl(
      'https://wa.me/${AppConfig.whatsapp}'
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
