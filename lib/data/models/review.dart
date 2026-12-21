class Review {
  final String productId, name, comment;
  final int stars;
  const Review(this.productId, this.name, this.stars, this.comment);
  Map<String, dynamic> toJson() => {'productId': productId, 'name': name,
    'stars': stars, 'comment': comment};
  factory Review.fromJson(Map<String, dynamic> j) => Review(
    j['productId'] as String, j['name'] as String,
    j['stars'] as int, j['comment'] as String);
}
