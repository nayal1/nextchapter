class Book {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.price,
    required this.rating,
    required this.ratingsCount,
    required this.genres,
    this.description = '',
    this.year,
    this.pages,
    this.coverId,
    this.coverIds = const [],
  });

  final String id; 
  final String title;
  final String author;
  final double price;
  final double rating;
  final int ratingsCount;
  final List<String> genres;
  final String description;
  final int? year;
  final int? pages;
  final int? coverId; 
  final List<int> coverIds; 

  bool get hasRating => ratingsCount > 0 && rating > 0;
  String get ratingLabel => rating.toStringAsFixed(1);
  String get priceLabel => '\$${price.toStringAsFixed(2)}';
  String get primaryGenre => genres.first;

  String? get coverUrl =>
      coverId == null ? null : coverUrlFor(coverId!, size: 'M');

  String get teaser {
    if (description.isNotEmpty) return description;
    final parts = <String>[];
    if (year != null) parts.add('First published in $year');
    if (pages != null) parts.add('$pages pages');
    return parts.isEmpty ? 'A story waiting to be discovered.' : parts.join(' · ');
  }

  static String coverUrlFor(int id, {String size = 'M'}) =>
      'https://covers.openlibrary.org/b/id/$id-$size.jpg';

  static double priceFor(String id) {
    final digits = RegExp(r'\d+').firstMatch(id)?.group(0) ?? '';
    final n = int.tryParse(digits) ?? id.hashCode.abs();
    return (999 + (n % 16) * 100) / 100;
  }

  factory Book.fromSearchJson(Map<String, dynamic> json) {
    final id = _asString(json['key'], '').split('/').last;
    final authors = json['author_name'];
    final subjects = json['subject'];
    final sentence = json['first_sentence'];
    final coverId = _asInt(json['cover_i']);

    var description = '';
    if (sentence is String) {
      description = sentence;
    } else if (sentence is List && sentence.isNotEmpty) {
      description = sentence.first.toString();
    }

    return Book(
      id: id,
      title: _asString(json['title'], 'Untitled'),
      author: authors is List && authors.isNotEmpty
          ? authors.first.toString()
          : 'Unknown author',
      price: priceFor(id),
      rating: _asDouble(json['ratings_average']),
      ratingsCount: _asInt(json['ratings_count']) ?? 0,
      genres: _genresFrom(subjects is List ? subjects : const []),
      description: description,
      year: _asInt(json['first_publish_year']),
      pages: _asInt(json['number_of_pages_median']),
      coverId: coverId,
      coverIds: coverId == null ? const [] : [coverId],
    );
  }

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'] as String,
      title: json['title'] as String,
      author: json['author'] as String,
      price: (json['price'] as num).toDouble(),
      rating: (json['rating'] as num).toDouble(),
      ratingsCount: (json['ratingsCount'] as num).toInt(),
      genres: (json['genres'] as List<dynamic>).map((e) => e.toString()).toList(),
      description: json['description'] as String? ?? '',
      year: (json['year'] as num?)?.toInt(),
      pages: (json['pages'] as num?)?.toInt(),
      coverId: (json['coverId'] as num?)?.toInt(),
      coverIds: (json['coverIds'] as List<dynamic>? ?? const [])
          .map((e) => (e as num).toInt())
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'author': author,
        'price': price,
        'rating': rating,
        'ratingsCount': ratingsCount,
        'genres': genres,
        'description': description,
        'year': year,
        'pages': pages,
        'coverId': coverId,
        'coverIds': coverIds,
      };
}

class SecretBook {
  const SecretBook({
    required this.genre,
    required this.ageRating,
    required this.price,
    required this.teaser,
  });

  final String genre;
  final String ageRating;
  final double price;
  final String teaser;

  String get priceLabel => '\$${price.toStringAsFixed(2)}';
}

String _asString(Object? v, String fallback) =>
    v is String && v.isNotEmpty ? v : fallback;

int? _asInt(Object? v) => v is num ? v.toInt() : null;

double _asDouble(Object? v) => v is num ? v.toDouble() : 0.0;

const _genreKeywords = <String, String>{
  'science fiction': 'Sci-Fi',
  'fantasy': 'Fantasy',
  'mystery': 'Mystery',
  'detective': 'Mystery',
  'thriller': 'Thriller',
  'horror': 'Horror',
  'romance': 'Romance',
  'historical': 'Historical',
  'history': 'History',
  'biograph': 'Biography',
  'memoir': 'Memoir',
  'self-help': 'Self-Help',
  'self help': 'Self-Help',
  'business': 'Business',
  'psychology': 'Psychology',
  'philosophy': 'Philosophy',
  'poetry': 'Poetry',
  'adventure': 'Adventure',
  'classic': 'Classics',
  'fiction': 'Fiction',
};

List<String> _genresFrom(List<dynamic> subjects) {
  final found = <String>{};
  for (final entry in _genreKeywords.entries) {
    final match =
        subjects.any((s) => s.toString().toLowerCase().contains(entry.key));
    if (match) found.add(entry.value);
    if (found.length == 3) break;
  }
  return found.isEmpty ? ['General'] : found.toList();
}