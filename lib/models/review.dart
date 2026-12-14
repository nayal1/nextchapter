class Review {
  const Review({
    required this.author,
    required this.rating,
    required this.text,
    required this.createdAt,
  });

  final String author;
  final int rating; 
  final String text;
  final DateTime createdAt;

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  String get dateLabel =>
      '${_months[createdAt.month - 1]} ${createdAt.day}, ${createdAt.year}';

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      author: json['author'] as String,
      rating: (json['rating'] as num).toInt(),
      text: json['text'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'author': author,
        'rating': rating,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
      };
}