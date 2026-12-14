import 'book.dart';

class CartItem {
  CartItem({required this.book, this.selected = true});

  final Book book;
  bool selected;

  Map<String, dynamic> toJson() => {
        'book': book.toJson(),
        'selected': selected,
      };

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      book: Book.fromJson(json['book'] as Map<String, dynamic>),
      selected: json['selected'] as bool? ?? true,
    );
  }
}