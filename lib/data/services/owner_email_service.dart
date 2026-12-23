import 'dart:convert';
import '../../core/config/app_config.dart';
import 'supabase_service.dart';

/// Owner email-code via Supabase Auth OTP, ONLY to the official
/// Kafaf email. Free tier: ~2 auth emails/hour, team members only,
/// so callers must rate-limit and never request per action.
/// Inactive until the Kafaf Supabase project is linked.
class OwnerEmailService {
  static bool get linked => AppConfig.supabaseReady;
  static Future<bool> sendCode({String? email}) async {
    if (!linked) return false;
    try {
      final req = await SupabaseService.request('POST', '/auth/v1/otp');
      if (req == null) return false;
      req.write(jsonEncode({'email': email ?? AppConfig.supportEmail,
        'create_user': false}));
      final res = await req.close();
      await res.drain<void>();
      return res.statusCode < 300;
    } catch (_) { return false; }
  }
  static Future<bool> verifyCode(String code, {String? email}) async {
    if (!linked || code.trim().length < 6) return false;
    try {
      final req = await SupabaseService.request('POST', '/auth/v1/verify');
      if (req == null) return false;
      req.write(jsonEncode({'type': 'email',
        'email': email ?? AppConfig.supportEmail, 'token': code.trim()}));
      final res = await req.close();
      await res.drain<void>();
      return res.statusCode < 300;
    } catch (_) { return false; }
  }
}
