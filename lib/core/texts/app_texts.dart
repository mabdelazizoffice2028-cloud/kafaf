import 'app_texts_ar.dart';
import 'app_texts_en.dart';
class Texts {
  final bool arabic;
  const Texts(this.arabic);
  String t(String key) =>
      (arabic ? textsAr : textsEn)[key] ?? textsAr[key] ?? key;
}
