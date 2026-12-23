import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kafaf/data/seed/seed_benefits.dart';
import 'package:kafaf/data/store/app_store.dart';
import 'package:kafaf/features/account/benefits_screen.dart';

void main() {
  test('benefits cover five products with warnings', () {
    expect(seedBenefits.length, 5);
    expect(seedBenefits.map((b) => b.title).join(),
        contains('حبة البركة'));
    for (final b in seedBenefits) {
      expect(b.nutrition, isNotEmpty);
      expect(b.uses, isNotEmpty);
      expect(b.howUse, isNotEmpty);
      expect(b.warnings, isNotEmpty);
    }
    expect(seedBenefits.first.warnings, contains('تحت سنة'));
  });
  testWidgets('benefits page renders and expands', (tester) async {
    final s = AppStore();
    await tester.pumpWidget(MaterialApp(
        home: BenefitsScreen(s)));
    expect(find.text('فوائد منتجاتنا'), findsWidgets);
    await tester.tap(find.text('العسل الطبيعي'));
    await tester.pumpAndSettle();
    expect(find.textContaining('خشونة الحلق'), findsOneWidget);
  });
}
