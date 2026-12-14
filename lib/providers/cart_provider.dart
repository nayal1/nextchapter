import 'package:flutter/foundation.dart';

import '../models/book.dart';
import '../models/cart_item.dart';
import '../services/storage_service.dart';

class CartProvider extends ChangeNotifier {
  CartProvider(this._storage) {
    _load();
  }

  static const _key = 'cart';

  final StorageService _storage;
  List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);
  int get count => _items.length;

  int get selectedCount => _items.where((item) => item.selected).length;
  bool get allSelected =>
      _items.isNotEmpty && _items.every((item) => item.selected);

  double get selectedTotal => _items
      .where((item) => item.selected)
      .fold(0.0, (sum, item) => sum + item.book.price);

  bool contains(String bookId) => _items.any((i) => i.book.id == bookId);
  int indexOf(String bookId) =>
      _items.indexWhere((item) => item.book.id == bookId);

  bool add(Book book) {
    if (contains(book.id)) return false;
    _items.insert(0, CartItem(book: book));
    _changed();
    return true;
  }

  void remove(String bookId) {
    _items.removeWhere((item) => item.book.id == bookId);
    _changed();
  }

  void restore(CartItem item, int index) {
    if (contains(item.book.id)) return;
    final at = index < 0
        ? 0
        : (index > _items.length ? _items.length : index);
    _items.insert(at, item);
    _changed();
  }

  void toggleSelected(String bookId) {
    final index = indexOf(bookId);
    if (index == -1) return;
    _items[index].selected = !_items[index].selected;
    _changed();
  }

  void setAllSelected(bool value) {
    for (final item in _items) {
      item.selected = value;
    }
    _changed();
  }

  void _changed() {
    notifyListeners();
    _storage.writeJson(_key, _items.map((item) => item.toJson()).toList());
  }

  void _load() {
    try {
      final raw = _storage.readJson(_key);
      if (raw is! List) return;
      _items = [
        for (final item in raw)
          if (item is Map<String, dynamic>) CartItem.fromJson(item),
      ];
    } catch (_) {
      _items = [];
    }
  }
}