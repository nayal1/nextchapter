import 'package:flutter/foundation.dart';

import '../models/book.dart';
import '../services/api_service.dart';
import '../utils/genre_queries.dart';

class RecommendationsProvider extends ChangeNotifier {
  RecommendationsProvider(this._api);

  final ApiService _api;

  List<Book> _books = [];
  List<String> _basedOn = [];
  String _lastKey = '';
  int _token = 0; 

  List<Book> get books => _books;

  List<String> get basedOn => _basedOn;

  void update(List<Book> favorites) {
    final key = favorites.map((book) => book.id).join(',');
    if (key == _lastKey) return;
    _lastKey = key;

    Future<void>.microtask(() => _load(favorites));
  }

  Future<void> _load(List<Book> favorites) async {
    final token = ++_token;

    final weights = <String, int>{};
    for (final book in favorites) {
      for (final genre in book.genres) {
        weights[genre] = (weights[genre] ?? 0) + 1;
      }
    }

    final sortedGenres = weights.keys.toList()
      ..sort((a, b) => weights[b]!.compareTo(weights[a]!));
    final chosen = sortedGenres.take(2).toList();

    if (chosen.isEmpty) {
      _books = [];
      _basedOn = [];
      notifyListeners();
      return;
    }

    final found = <String, Book>{};
    try {
      for (final genre in chosen) {
        final result = await _api.searchBooks(
          genreQuery(genre),
          limit: 12,
          sort: 'readinglog',
        );
        for (final book in result) {
          found.putIfAbsent(book.id, () => book);
        }
        if (token != _token) return;
      }
    } on ApiException {
      return;
    }
    if (token != _token) return;

    final favoriteIds = favorites.map((book) => book.id).toSet();
    final candidates = found.values
        .where((book) => !favoriteIds.contains(book.id))
        .toList();

    final ranked = <MapEntry<Book, int>>[];
    for (var i = 0; i < candidates.length; i++) {
      final book = candidates[i];
      var score = 0;
      for (final genre in book.genres) {
        score += weights[genre] ?? 0;
      }
      ranked.add(MapEntry(book, score * 1000 - i));
    }
    ranked.sort((a, b) => b.value.compareTo(a.value));

    _books = ranked.take(8).map((entry) => entry.key).toList();
    _basedOn = chosen;
    notifyListeners();
  }
}