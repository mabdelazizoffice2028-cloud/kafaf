import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kafaf/core/theme/app_colors.dart';
import 'package:kafaf/data/models/shop_settings.dart';
import 'package:kafaf/data/services/contact_service.dart';
double lum(Color c) {
  double f(double v) => v <= 0.04045 ? v / 12.92
      : pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
}
double contrast(Color a, Color b) {
  final x = lum(a), y = lum(b);
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}
void main() {
  test('contact mode both/whatsapp/telegram respected', () {
    final s = ShopSettings(whatsapp: '2010', telegram: '@kafaf');
    expect(s.useWhatsapp && s.useTelegram, isTrue);
    s.contactMode = 'whatsapp';
    expect(s.useWhatsapp && !s.useTelegram, isTrue);
    s.contactMode = 'telegram';
    expect(!s.useWhatsapp && s.useTelegram, isTrue);
    s.telegram = '';
    expect(s.useTelegram, isFalse);
  });
  test('telegram url from username, link, phone', () {
    expect(ContactService.telegramUrl('@kafaf'), 'https://t.me/kafaf');
    expect(ContactService.telegramUrl('t.me/kafaf'),
        'https://t.me/kafaf');
    expect(ContactService.telegramUrl('+20 101 751 5919'),
        'https://t.me/+201017515919');
    expect(ContactService.telegramUrl('https://t.me/x'),
        'https://t.me/x');
  });
  test('settings round trip keeps contact and store control', () {
    final s = ShopSettings(contactMode: 'telegram', telegram: '@k',
      callPhone: '010', storeOpen: false, announcement: 'hi',
      announcementOn: true, minOrder: 50, showContactFab: false);
    final r = ShopSettings.fromJson(s.toJson());
    expect(r.contactMode, 'telegram');
    expect(r.telegram, '@k');
    expect(r.storeOpen, isFalse);
    expect(r.minOrder, 50);
    expect(r.showContactFab, isFalse);
  });
  test('key text/background pairs pass 4.5 contrast', () {
    final pairs = <(Color, Color)>[
      (AppColors.ink, AppColors.white),
      (AppColors.ink, AppColors.cream),
      (AppColors.muted, AppColors.white),
      (AppColors.muted, AppColors.cream),
      (AppColors.white, AppColors.olive),
      (AppColors.ink, AppColors.whatsapp),
      (AppColors.white, AppColors.telegram),
      (AppColors.goldLight, AppColors.wood),
      (AppColors.cream, AppColors.oliveDark),
      (AppColors.white, AppColors.danger),
      (AppColors.gold, AppColors.white),
      (AppColors.honey, AppColors.white),
    ];
    for (final (a, b) in pairs) {
      expect(contrast(a, b), greaterThanOrEqualTo(4.5),
          reason: '$a on $b');
    }
  });
}
