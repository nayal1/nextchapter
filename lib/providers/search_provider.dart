import 'package:flutter/foundation.dart';

import '../models/book.dart';
import '../services/api_service.dart';

enum SearchStatus { idle, loading, success, error }

class SearchProvider extends ChangeNotifier {
  SearchProvider(this._api);

  final ApiService _api;

  SearchStatus _status = SearchStatus.idle;
  String _query = '';
  String _error = '';
  List<Book> _results = [];
  int _token = 0;

  SearchStatus get status => _status;
  String get query => _query;
  String get errorMessage => _error;
  List<Book> get results => _results;

  Future<void> search(String input) async {
    final query = _clean(input);

    if (query.isEmpty) {
      _token++;
      _status = SearchStatus.idle;
      _query = '';
      _results = [];
      notifyListeners();
      return;
    }

    final token = ++_token;
    _query = query;
    _status = SearchStatus.loading;
    notifyListeners();

    try {
      final books = await _api.searchBooks(query, limit: 20);
      if (token != _token) return;
      _results = books;
      _status = SearchStatus.success;
    } on ApiException catch (e) {
      if (token != _token) return;
      _error = e.message;
      _status = SearchStatus.error;
    }
    notifyListeners();
  }

  Future<void> retry() => search(_query);

  String _clean(String text) => text
      .replaceAll(RegExp(r'[:"()\[\]{}^~*?\\/!+]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}