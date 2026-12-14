class SecretPick {
  const SecretPick({
    required this.id,
    required this.genre,
    required this.ageRating,
    required this.price,
    required this.teaser,
  });

  final String id;
  final String genre;
  final String ageRating;
  final double price;
  final String teaser;

  String get priceLabel => '\$${price.toStringAsFixed(2)}';

  factory SecretPick.fromJson(Map<String, dynamic> json) {
    return SecretPick(
      id: json['id'] as String,
      genre: json['genre'] as String,
      ageRating: json['ageRating'] as String,
      price: (json['price'] as num).toDouble(),
      teaser: json['teaser'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'genre': genre,
        'ageRating': ageRating,
        'price': price,
        'teaser': teaser,
      };
}