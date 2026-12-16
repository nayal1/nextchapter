import 'package:flutter/foundation.dart';

import '../models/book.dart';
import '../models/cart_item.dart';
import '../models/secret_pick.dart';
import '../services/storage_service.dart';

class CartProvider extends ChangeNotifier {
  CartProvider(this._storage) {
    _load();
  }

  static const _key = 'cart';

  static const maxQuantity = 10;

  final StorageService _storage;
  List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);
  int get count => _items.length;

  List<CartItem> get selectedItems =>
      _items.where((item) => item.selected).toList();
  int get selectedCount => selectedItems.length;
  bool get allSelected =>
      _items.isNotEmpty && _items.every((item) => item.selected);

  double get selectedTotal =>
      selectedItems.fold(0.0, (sum, item) => sum + item.total);

  bool contains(String id) => _items.any((item) => item.id == id);
  int indexOf(String id) => _items.indexWhere((item) => item.id == id);

  bool add(Book book) {
    if (contains(book.id)) return false;
    _items.insert(0, CartItem.fromBook(book));
    _changed();
    return true;
  }

  bool addSecret(SecretPick pick) {
    final item = CartItem.fromSecret(pick);
    if (contains(item.id)) return false;
    _items.insert(0, item);
    _changed();
    return true;
  }

  void increment(String id) {
    final index = indexOf(id);
    if (index == -1) return;

    final item = _items[index];
    if (item.isSecret || item.quantity >= maxQuantity) return;
    item.quantity += 1;
    _changed();
  }

  void decrement(String id) {
    final index = indexOf(id);
    if (index == -1) return;

    final item = _items[index];
    if (item.quantity <= 1) return;
    item.quantity -= 1;
    _changed();
  }

  void remove(String id) {
    _items.removeWhere((item) => item.id == id);
    _changed();
  }

  void removeMany(Iterable<String> ids) {
    final toRemove = ids.toSet();
    _items.removeWhere((item) => toRemove.contains(item.id));
    _changed();
  }

  void restore(CartItem item, int index) {
    if (contains(item.id)) return;
    final at = index < 0
        ? 0
        : (index > _items.length ? _items.length : index);
    _items.insert(at, item);
    _changed();
  }

  void toggleSelected(String id) {
    final index = indexOf(id);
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