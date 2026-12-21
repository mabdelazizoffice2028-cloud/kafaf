import '../../core/config/app_config.dart';
import 'platform_service.dart';
class WhatsappService {
  static void order(String message) {
    final url = 'https://wa.me/${AppConfig.whatsapp}'
        '?text=${Uri.encodeComponent(message)}';
    PlatformService.openUrl(url);
  }
  static void ask(String productName) =>
      order('السلام عليكم، عايز أستفسر عن: $productName');
}
