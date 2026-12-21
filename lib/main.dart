import 'package:flutter/material.dart';
import 'app/kafaf_app.dart';
import 'core/texts/app_texts.dart';
import 'core/theme/app_colors.dart';
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  ErrorWidget.builder = (_) => Material(
    color: AppColors.cream,
    child: Center(child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(const Texts(true).t('errGeneric'),
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 18)))));
  runApp(const KafafApp());
}
