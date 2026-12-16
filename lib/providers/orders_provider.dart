import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/book.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/secret_pick.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../utils/genre_queries.dart';

class OrdersProvider extends ChangeNotifier {
  OrdersProvider(this._storage, this._api) {
    _load();
  }

  static const _key = 'orders';

  final StorageService _storage;
  final ApiService _api;
  final _random = Random();
  List<Order> _orders = [];

  List<Order> get orders => List.unmodifiable(_orders);
  int get count => _orders.length;

  Set<String> get purchasedSecretIds {
    final ids = <String>{};
    for (final order in _orders) {
      for (final line in order.lines) {
        final id = line.secretId;
        if (id != null) ids.add(id);
      }
    }
    return ids;
  }

  Set<String> get ownedBookIds {
    final ids = <String>{};
    for (final order in _orders) {
      for (final line in order.lines) {
        final book = line.book;
        if (book != null) ids.add(book.id);
      }
    }
    return ids;
  }

  Future<Order> placeOrder(List<CartItem> items) async {
    final lines = <OrderLine>[];
    final alreadyOwned = ownedBookIds;
    final revealedNow = <String>{}; 

    for (final item in items) {
      final pick = item.secret;

      if (pick != null) {
        final revealed = await _reveal(pick, {...alreadyOwned, ...revealedNow});
        if (revealed != null) revealedNow.add(revealed.id);

        lines.add(
          OrderLine(
            title: revealed?.title ?? 'Secret Book',
            subtitle: revealed != null
                ? 'by ${revealed.author}'
                : '${pick.genre} · Age ${pick.ageRating}',
            price: pick.price,
            book: revealed,
            wasSecret: true,
            secretId: pick.id,
          ),
        );
      } else {
        final book = item.book!;
        lines.add(
          OrderLine(
            title: book.title,
            subtitle: 'by ${book.author}',
            price: book.price,
            quantity: item.quantity,
            book: book,
          ),
        );
      }
    }

    final number = (DateTime.now().millisecondsSinceEpoch % 1000000)
        .toString()
        .padLeft(6, '0');

    final order = Order(
      id: 'NC-$number',
      createdAt: DateTime.now(),
      lines: lines,
    );

    _orders.insert(0, order);
    notifyListeners();
    _storage.writeJson(_key, _orders.map((o) => o.toJson()).toList());
    return order;
  }

  Future<Book?> _reveal(SecretPick pick, Set<String> exclude) async {
    try {
      final books = await _api.searchBooks(
        genreQuery(pick.genre),
        limit: 12,
        sort: 'readinglog',
      );
      if (books.isEmpty) return null;

      final fresh = books.where((b) => !exclude.contains(b.id)).toList();
      final pool = fresh.isEmpty ? books : fresh;
      return pool[_random.nextInt(pool.length)];
    } on ApiException {
      return null;
    }
  }

  void _load() {
    try {
      final raw = _storage.readJson(_key);
      if (raw is! List) return;
      _orders = [
        for (final item in raw)
          if (item is Map<String, dynamic>) Order.fromJson(item),
      ];
    } catch (_) {
      _orders = [];
    }
  }
}