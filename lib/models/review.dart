/// One customer review inside a product's "reviews" list.
class Review {
  const Review({
    required this.rating,
    required this.comment,
    required this.reviewerName,
    required this.date,
  });

  final int rating; // 1..5 stars
  final String comment;
  final String reviewerName;
  final DateTime date;

  factory Review.fromJson(Map<String, dynamic> json) => Review(
        // Cast to num first: if the server ever sends 4.0 instead of 4,
        // `as int` would crash. num covers both int and double.
        rating: (json['rating'] as num).toInt(),
        comment: json['comment'] as String,
        reviewerName: json['reviewerName'] as String,
        // JSON has no date type: the date arrives as an ISO-8601 string.
        date: DateTime.parse(json['date'] as String),
      );
}
