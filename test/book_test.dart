import 'package:flutter_test/flutter_test.dart';
import 'package:nextchapter/models/book.dart';

void main() {
  group('Book.fromSearchJson', () {
    test('parses an Open Library document', () {
      final book = Book.fromSearchJson({
        'key': '/works/OL82563W',
        'title': 'Harry Potter',
        'author_name': ['J. K. Rowling'],
        'cover_i': 123,
        'first_publish_year': 1997,
        'ratings_average': 4, // целое число вместо дробного
        'ratings_count': 10,
        'subject': ['Fantasy fiction', 'Wizards'],
        'number_of_pages_median': 320,
      });

      expect(book.id, 'OL82563W');
      expect(book.author, 'J. K. Rowling');
      expect(book.rating, 4.0);
      expect(book.genres, contains('Fantasy'));
      expect(book.coverUrl, contains('123'));
    });

    test('does not crash when fields are missing', () {
      final book = Book.fromSearchJson({'key': '/works/OL1W'});

      expect(book.title, 'Untitled');
      expect(book.author, 'Unknown author');
      expect(book.hasRating, false);
      expect(book.genres, ['General']);
    });
  });

  test('price is stable and in range', () {
    final price = Book.priceFor('OL82563W');
    expect(price, Book.priceFor('OL82563W'));
    expect(price, inInclusiveRange(9.99, 24.99));
  });

  test('toJson / fromJson round trip', () {
    final original = Book.fromSearchJson({
      'key': '/works/OL5W',
      'title': 'Dune',
      'author_name': ['Frank Herbert'],
      'cover_i': 7,
    });
    final restored = Book.fromJson(original.toJson());

    expect(restored.id, original.id);
    expect(restored.price, original.price);
    expect(restored.coverIds, original.coverIds);
  });
}