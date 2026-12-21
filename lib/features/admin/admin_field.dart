import 'package:flutter/material.dart';
Widget adminField(TextEditingController c, String label,
    {bool number = false, int lines = 1}) => Padding(
  padding: const EdgeInsets.only(bottom: 10),
  child: TextField(controller: c, maxLines: lines,
    keyboardType: number ? TextInputType.number : TextInputType.text,
    decoration: InputDecoration(labelText: label)));
Widget adminTitle(String x) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 10),
  child: Text(x, style: const TextStyle(
      fontSize: 18, fontWeight: FontWeight.bold)));
