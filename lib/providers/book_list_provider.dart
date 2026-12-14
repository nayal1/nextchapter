import 'package:flutter/foundation.dart';

import '../models/book.dart';
import '../services/storage_service.dart';

class BookListProvider extends ChangeNotifier {
  BookListProvider(this._storage, this._key) {
    _load();
  }

  final StorageService _storage;
  final String _key;
  List<Book> _books = [];

  List<Book> get books => List.unmodifiable(_books);
  int get count => _books.length;

  bool contains(String id) => _books.any((book) => book.id == id);
  int indexOf(String id) => _books.indexWhere((book) => book.id == id);

  void add(Book book) {
    if (contains(book.id)) return;
    _books.insert(0, book);
    _changed();
  }

  void remove(String id) {
    _books.removeWhere((book) => book.id == id);
    _changed();
  }

  void restore(Book book, int index) {
    if (contains(book.id)) return;
    final at = index < 0
        ? 0
        : (index > _books.length ? _books.length : index);
    _books.insert(at, book);
    _changed();
  }

  void _changed() {
    notifyListeners();
    _storage.writeJson(_key, _books.map((book) => book.toJson()).toList());
  }

  void _load() {
    try {
      final raw = _storage.readJson(_key);
      if (raw is! List) return;
      _books = [
        for (final item in raw)
          if (item is Map<String, dynamic>) Book.fromJson(item),
      ];
    } catch (_) {
      _books = [];
    }
  }
}