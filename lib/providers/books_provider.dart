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

    try {
      final top = await _api.searchBooks(_queryFor(_genre),
          limit: _limit, sort: _popular);
      final recommended = await _api.searchBooks(_recommendedQuery,
          limit: _limit, sort: _wanted);
      final fiction =
          await _api.searchBooks(_fictionQuery, limit: _limit, sort: _popular);
      final business = await _api.searchBooks(_businessQuery,
          limit: _limit, sort: _popular);
      final fantasy =
          await _api.searchBooks(_fantasyQuery, limit: _limit, sort: _popular);

      _topBooks = top;
      _recommended = recommended;
      _fiction = fiction;
      _business = business;
      _fantasy = fantasy;

      _status = LoadStatus.success;
      _topStatus = LoadStatus.success;
      _topError = '';
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      final keepOldData = silent && _status == LoadStatus.success;
      if (!keepOldData) {
        _status = LoadStatus.error;
        _errorMessage = e.message;
      }
      notifyListeners();
      return false;
    }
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