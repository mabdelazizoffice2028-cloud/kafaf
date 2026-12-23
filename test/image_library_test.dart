import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kafaf/data/models/product.dart';
import 'package:kafaf/data/store/app_store.dart';
import 'package:kafaf/data/store/store_images.dart';
import 'package:kafaf/data/store/store_orders.dart';
import 'package:kafaf/features/admin/product_form.dart';
import 'package:kafaf/widgets/product_image.dart';

void main() {
  test('library: upload once, reuse many sizes, no duplicate', () {
    final s = AppStore();
    final img = s.addLibraryImage('عسل أسيوطي', '/data/img1.jpg');
    final again = s.addLibraryImage('نسخة', '/data/img1.jpg');
    expect(again.id, img.id);
    expect(s.imageLibrary.length, 1);
    for (final w in ['ربع كيلو', 'نصف كيلو', 'كيلو']) {
      s.upsertProduct(Product(id: 'x$w', categoryId: 'honey',
        nameAr: 'عسل أسيوطي', nameEn: 'Asyuti', descAr: '',
        weight: w, price: 100, image: img.path, imageId: img.id));
    }
    expect(s.imageUseCount(img.id), 3);
    expect(s.imageFor(s.byId('xكيلو')!), '/data/img1.jpg');
    // sync payload references image_id only, never the file/path
    final payloads = s.syncQueue.map((e) => e['payload'] as Map);
    expect(payloads.any((p) => p['image_id'] == img.id), isTrue);
    expect(payloads.any((p) => '${p.values}'.contains('/data/')),
        isFalse);
  });
  test('library rename + delete keeps product photo snapshot', () {
    final s = AppStore();
    final img = s.addLibraryImage('طحينة', '/data/t.jpg');
    s.upsertProduct(Product(id: 't1', categoryId: 'tahini',
      nameAr: 'طحينة', nameEn: 'Tahini', descAr: '', weight: 'كيلو',
      price: 200, image: img.path, imageId: img.id));
    s.editLibraryImage(img.id, name: 'طحينة سمسم صافي');
    expect(s.libraryById(img.id)!.name, 'طحينة سمسم صافي');
    s.deleteLibraryImage(img.id);
    expect(s.imageLibrary, isEmpty);
    expect(s.byId('t1')!.imageId, '');
    expect(s.imageFor(s.byId('t1')!), '/data/t.jpg');
  });
  test('library search/filter/sort/replace/alt/category', () {
    final s = AppStore();
    final a = s.addLibraryImage('عسل أحمر', '/data/a.jpg',
        alt: 'برطمان عسل أحمر', category: 'عسل');
    s.addLibraryImage('طحينة', '/data/b.jpg', category: 'طحينة');
    expect(s.searchLibrary('أحمر', '').single.id, a.id);
    expect(s.searchLibrary('', 'طحينة').single.name, 'طحينة');
    expect(s.searchLibrary('', '', byName: true).first.name, 'طحينة');
    s.upsertProduct(Product(id: 'r1', categoryId: 'honey',
      nameAr: 'عسل', nameEn: 'Honey', descAr: '', weight: 'كيلو',
      price: 100, image: a.path, imageId: a.id));
    s.replaceLibraryImage(a.id, '/data/a2.jpg');
    expect(s.libraryById(a.id)!.path, '/data/a2.jpg');
    expect(s.imageFor(s.byId('r1')!), '/data/a2.jpg');
    expect(s.altFor(s.byId('r1')!), 'برطمان عسل أحمر');
    expect(s.productsUsing(a.id).single.id, 'r1');
  });
  testWidgets('missing image shows clear placeholder, no crash',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
        home: ProductImage('/data/does-not-exist.jpg', height: 100)));
    await tester.runAsync(() => Future<void>.delayed(
        const Duration(milliseconds: 300)));
    await tester.pump();
    expect(find.byIcon(Icons.image_not_supported_outlined),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('product form shows attach/library/camera buttons',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final s = AppStore();
    await tester.pumpWidget(MaterialApp(home: ProductForm(s)));
    await tester.pump();
    expect(find.text(s.texts.t('attachImage')), findsOneWidget);
    expect(find.text(s.texts.t('chooseFromLibrary')), findsOneWidget);
    expect(find.text(s.texts.t('fromCamera')), findsOneWidget);
    expect(find.text(s.texts.t('imageUrl')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
