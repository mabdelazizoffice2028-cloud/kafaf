import 'package:flutter/material.dart';
/// One place for user messages: clear, short, never technical.
void showAppSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(message, style: const TextStyle(fontSize: 16)),
    behavior: SnackBarBehavior.floating,
    duration: const Duration(seconds: 3)));
}
