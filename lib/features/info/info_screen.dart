import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
/// Generic info page (FAQ / shipping / returns / guarantee).
class InfoScreen extends StatelessWidget {
  final Texts t;
  final String titleKey, bodyKey;
  const InfoScreen(this.t, this.titleKey, this.bodyKey, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(t.t(titleKey))),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const Icon(Icons.verified, size: 56),
      const SizedBox(height: 16),
      Text(t.t(bodyKey),
        style: const TextStyle(fontSize: 18, height: 1.8)),
    ]));
}
