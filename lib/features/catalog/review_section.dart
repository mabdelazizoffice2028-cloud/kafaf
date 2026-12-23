import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/texts/app_texts.dart';
import '../../data/models/review.dart';
import '../../data/store/app_store.dart';
import '../../data/store/store_orders.dart';
import '../../widgets/rating_stars.dart';
import '../../widgets/app_snack.dart';
class ReviewSection extends StatefulWidget {
  final AppStore store;
  final String productId;
  const ReviewSection(this.store, this.productId, {super.key});
  @override State<ReviewSection> createState() => _State();
}
class _State extends State<ReviewSection> {
  final name = TextEditingController(), comment = TextEditingController();
  int stars = 5;
  @override
  Widget build(BuildContext context) {
    final t = Texts(widget.store.arabic);
    final list = widget.store.reviews
        .where((r) => r.productId == widget.productId && r.approved).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(t.t('reviews'), style: const TextStyle(
        fontSize: 20, fontWeight: FontWeight.bold)),
      for (final r in list)
        ListTile(title: Text(r.name), subtitle: Text(r.comment),
          trailing: RatingStars(r.stars.toDouble())),
      const SizedBox(height: 8),
      Text(t.t('writeReview'), style: const TextStyle(
        fontSize: 17, fontWeight: FontWeight.bold)),
      Row(children: [
        for (int i = 1; i <= 5; i++)
          IconButton(icon: Icon(i <= stars ? Icons.star : Icons.star_border,
            color: AppColors.amber),
            onPressed: () => setState(() => stars = i)),
      ]),
      TextField(controller: name,
        decoration: InputDecoration(hintText: t.t('yourName'))),
      const SizedBox(height: 8),
      TextField(controller: comment,
        decoration: InputDecoration(hintText: t.t('comment'))),
      const SizedBox(height: 8),
      ElevatedButton(onPressed: () {
        if (name.text.trim().isEmpty || comment.text.trim().isEmpty) return;
        widget.store.addReview(Review(widget.productId,
          name.text.trim(), stars, comment.text.trim()));
        name.clear(); comment.clear(); setState(() {});
        showAppSnack(context, t.t('reviewPendingMsg'));
      }, child: Text(t.t('send'))),
    ]);
  }
}
