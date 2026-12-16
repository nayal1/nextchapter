import 'book.dart';
import 'secret_pick.dart';

class CartItem {
  CartItem._({
    this.book,
    this.secret,
    this.selected = true,
    this.quantity = 1,
  });

  factory CartItem.fromBook(Book book) => CartItem._(book: book);
  factory CartItem.fromSecret(SecretPick secret) =>
      CartItem._(secret: secret);

  final Book? book;
  final SecretPick? secret;
  bool selected;
  int quantity; 

  bool get isSecret => secret != null;

  String get id => isSecret ? 'secret-${secret!.id}' : book!.id;

  double get price => isSecret ? secret!.price : book!.price;

  double get total => price * quantity;

  String get title => isSecret ? 'Secret Book' : book!.title;
  String get subtitle => isSecret
      ? '${secret!.genre} · Age ${secret!.ageRating}'
      : book!.author;

  Map<String, dynamic> toJson() => {
        'book': book?.toJson(),
        'secret': secret?.toJson(),
        'selected': selected,
        'quantity': quantity,
      };

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final selected = json['selected'] as bool? ?? true;
    final quantity = (json['quantity'] as num?)?.toInt() ?? 1;
    final secretJson = json['secret'];

    if (secretJson is Map<String, dynamic>) {
      return CartItem._(
        secret: SecretPick.fromJson(secretJson),
        selected: selected,
      );
    }
    return CartItem._(
      book: Book.fromJson(json['book'] as Map<String, dynamic>),
      selected: selected,
      quantity: quantity < 1 ? 1 : quantity,
    );
  }
}