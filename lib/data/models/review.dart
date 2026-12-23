/// Customer review. New reviews wait for admin approval before
/// other customers see them (approved=false on creation).
class Review {
  final String productId, name, comment;
  final int stars;
  final bool approved;
  const Review(this.productId, this.name, this.stars, this.comment,
      {this.approved = false});
  Review copyWith({bool? approved}) => Review(productId, name, stars,
      comment, approved: approved ?? this.approved);
  String get id => '$productId-$name-${comment.hashCode}';
  Map<String, dynamic> toJson() => {'productId': productId, 'name': name,
    'stars': stars, 'comment': comment, 'approved': approved};
  factory Review.fromJson(Map<String, dynamic> j) => Review(
    j['productId'] as String, j['name'] as String,
    j['stars'] as int, j['comment'] as String,
    approved: (j['approved'] ?? true) as bool);
}
