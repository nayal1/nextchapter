import 'package:flutter/foundation.dart';

import '../models/book.dart';
import '../models/work_details.dart';
import '../services/api_service.dart';

enum LoadStatus { loading, success, error }

class BooksProvider extends ChangeNotifier {
  BooksProvider(this._api);

  final ApiService _api;

  static const genres = [
    'All',
    'Fiction',
    'Fantasy',
    'Sci-Fi',
    'Mystery',
    'Romance',
    'Self-Help',
    'Business',
    'History',
  ];

  static const _eng = ' AND language:eng';
  static const _limit = 12;
  static const _popular = 'readinglog';
  static const _wanted = 'want_to_read';

  static const _genreQueries = <String, String>{
    'All': 'language:eng',
    'Fiction': 'subject:fiction$_eng',
    'Fantasy': 'subject:fantasy$_eng',
    'Sci-Fi': 'subject:"science fiction"$_eng',
    'Mystery': 'subject:mystery$_eng',
    'Romance': 'subject:romance$_eng',
    'Self-Help': 'subject:"self-help"$_eng',
    'Business': 'subject:business$_eng',
    'History': 'subject:history$_eng',
  };

  static const _recommendedQuery =
      '(subject:fiction OR subject:mystery OR subject:romance)$_eng';
  static const _fictionQuery = 'subject:fiction$_eng';
  static const _businessQuery =
      '(subject:business OR subject:"self-help")$_eng';
  static const _fantasyQuery =
      '(subject:fantasy OR subject:"science fiction")$_eng';

  LoadStatus _status = LoadStatus.loading;
  String _errorMessage = '';

  List<Book> _recommended = [];
  List<Book> _fiction = [];
  List<Book> _business = [];
  List<Book> _fantasy = [];

  String _genre = 'All';
  LoadStatus _topStatus = LoadStatus.loading;
  String _topError = '';
  List<Book> _topBooks = [];

  final Map<String, WorkDetails> _detailsCache = {};

  LoadStatus get status => _status;
  String get errorMessage => _errorMessage;
  List<Book> get recommended => _recommended;
  List<Book> get fiction => _fiction;
  List<Book> get business => _business;
  List<Book> get fantasy => _fantasy;

  String get selectedGenre => _genre;
  LoadStatus get topStatus => _topStatus;
  String get topError => _topError;
  List<Book> get topBooks => _topBooks;

  String _queryFor(String genre) =>
      _genreQueries[genre] ?? _genreQueries['All']!;

  Future<WorkDetails> getDetails(String bookId) async {
    final cached = _detailsCache[bookId];
    if (cached != null) return cached;

    final details = await _api.fetchWorkDetails(bookId);
    _detailsCache[bookId] = details;
    return details;
  }

  Future<bool> loadHome({bool silent = false}) async {
    if (!silent) {
      _status = LoadStatus.loading;
      _topStatus = LoadStatus.loading;
      _errorMessage = '';
      notifyListeners();
    }

    String? firstError;

    Future<List<Book>?> fetch(String query, String sort) async {
      try {
        return await _api.searchBooks(query, limit: _limit, sort: sort);
      } on ApiException catch (e) {
        firstError ??= e.message;
        return null;
      }
    }

    final top = await fetch(_queryFor(_genre), _popular);
    final recommended = await fetch(_recommendedQuery, _wanted);
    final fiction = await fetch(_fictionQuery, _popular);
    final business = await fetch(_businessQuery, _popular);
    final fantasy = await fetch(_fantasyQuery, _popular);

    final allFailed = top == null &&
        recommended == null &&
        fiction == null &&
        business == null &&
        fantasy == null;

    if (allFailed) {
      final keepOldData = silent && _status == LoadStatus.success;
      if (!keepOldData) {
        _status = LoadStatus.error;
        _errorMessage = firstError ?? 'Something went wrong.';
      }
      notifyListeners();
      return false;
    }

    _recommended = recommended ?? _recommended;
    _fiction = fiction ?? _fiction;
    _business = business ?? _business;
    _fantasy = fantasy ?? _fantasy;

    if (top != null) {
      _topBooks = top;
      _topStatus = LoadStatus.success;
      _topError = '';
    } else if (_topBooks.isEmpty) {
      _topStatus = LoadStatus.error;
      _topError = firstError ?? 'Something went wrong.';
    } else {
      _topStatus = LoadStatus.success;
    }

    _status = LoadStatus.success;
    notifyListeners();
    return firstError == null;
  }

  Future<void> selectGenre(String genre) async {
    if (genre == _genre && _topStatus == LoadStatus.success) return;
    _genre = genre;
    await _loadTop();
  }

  Future<void> retryTop() => _loadTop();

  Future<void> _loadTop() async {
    final requested = _genre;
    _topStatus = LoadStatus.loading;
    _topError = '';
    notifyListeners();

    try {
      final books = await _api.searchBooks(
        _queryFor(requested),
        limit: _limit,
        sort: _popular,
      );
      if (requested != _genre) return;
      _topBooks = books;
      _topStatus = LoadStatus.success;
    } on ApiException catch (e) {
      if (requested != _genre) return;
      _topStatus = LoadStatus.error;
      _topError = e.message;
    }
    notifyListeners();
  }
}