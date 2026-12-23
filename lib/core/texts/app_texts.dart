import 'app_texts_ar.dart';
import 'app_texts_admin.dart';
import 'app_texts_auth.dart';
import 'app_texts_contact.dart';
import 'app_texts_en.dart';
import 'app_texts_extra.dart';
class Texts {
  final bool arabic;
  const Texts(this.arabic);
  String t(String key) =>
      (arabic ? textsAr : textsEn)[key] ??
      (arabic ? textsAuthAr : textsAuthEn)[key] ??
      (arabic ? textsAdminAr : textsAdminEn)[key] ??
      (arabic ? textsContactAr : textsContactEn)[key] ??
      (arabic ? textsExtraAr : textsExtraEn)[key] ??
      textsAr[key] ?? textsAuthAr[key] ?? key;
}
