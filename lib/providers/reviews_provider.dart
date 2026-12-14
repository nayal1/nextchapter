import 'package:flutter/foundation.dart';

import '../models/review.dart';
import '../services/storage_service.dart';

class ReviewsProvider extends ChangeNotifier {
  ReviewsProvider(this._storage) {
    _load();
  }

  static const _key = 'reviews';

  final StorageService _storage;
  final Map<String, List<Review>> _byBook = {};

  List<Review> forBook(String bookId) =>
      List.unmodifiable(_byBook[bookId] ?? const <Review>[]);

  void add(String bookId, Review review) {
    _byBook.putIfAbsent(bookId, () => []).insert(0, review);
    notifyListeners();
    _storage.writeJson(_key, {
      for (final entry in _byBook.entries)
        entry.key: entry.value.map((r) => r.toJson()).toList(),
    });
  }

  void _load() {
    try {
      final raw = _storage.readJson(_key);
      if (raw is! Map) return;
      raw.forEach((key, value) {
        if (value is List) {
          _byBook[key.toString()] = [
            for (final item in value)
              if (item is Map<String, dynamic>) Review.fromJson(item),
          ];
        }
      });
    } catch (_) {
      _byBook.clear();
    }
  }
}