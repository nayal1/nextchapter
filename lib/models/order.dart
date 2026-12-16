import '../data/secret_picks.dart';
import 'book.dart';

class OrderLine {
  const OrderLine({
    required this.title,
    required this.subtitle,
    required this.price,
    this.quantity = 1,
    this.book,
    this.wasSecret = false,
    this.secretId,
  });

  final String title;
  final String subtitle;
  final double price; 
  final int quantity;
  final Book? book;
  final bool wasSecret;
  final String? secretId; 

  double get total => price * quantity;
  String get priceLabel => '\$${price.toStringAsFixed(2)}';
  String get totalLabel => '\$${total.toStringAsFixed(2)}';

  factory OrderLine.fromJson(Map<String, dynamic> json) {
    final bookJson = json['book'];
    final wasSecret = json['wasSecret'] as bool? ?? false;
    final price = (json['price'] as num).toDouble();

    var secretId = json['secretId'] as String?;
    if (wasSecret && secretId == null) {
      for (final pick in secretPicks) {
        if (pick.price == price) {
          secretId = pick.id;
          break;
        }
      }
    }

    return OrderLine(
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      price: price,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      book: bookJson is Map<String, dynamic> ? Book.fromJson(bookJson) : null,
      wasSecret: wasSecret,
      secretId: secretId,
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'subtitle': subtitle,
        'price': price,
        'quantity': quantity,
        'book': book?.toJson(),
        'wasSecret': wasSecret,
        'secretId': secretId,
      };
}

class Order {
  const Order({
    required this.id,
    required this.createdAt,
    required this.lines,
  });

  final String id;
  final DateTime createdAt;
  final List<OrderLine> lines;

  double get total => lines.fold(0.0, (sum, line) => sum + line.total);
  String get totalLabel => '\$${total.toStringAsFixed(2)}';

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  String get dateLabel =>
      '${_months[createdAt.month - 1]} ${createdAt.day}, ${createdAt.year}';

  factory Order.fromJson(Map<String, dynamic> json) {
    final rawLines = json['lines'] as List;
    return Order(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      lines: [
        for (final line in rawLines)
          OrderLine.fromJson(line as Map<String, dynamic>),
      ],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'lines': lines.map((line) => line.toJson()).toList(),
      };
}