import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/book.dart';
import '../models/work_details.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _host = 'openlibrary.org';

  static const _retryableStatuses = {429, 502, 503, 504};
  static const _maxRetries = 2;

  static const _searchFields = 'key,title,author_name,cover_i,'
      'first_publish_year,ratings_average,ratings_count,subject,'
      'number_of_pages_median,first_sentence';

  static const _headers = {
    'User-Agent': 'NextChapter/1.0 (Flutter student project)',
    'Accept': 'application/json',
  };

  Future<List<Book>> searchBooks(
    String query, {
    int limit = 20,
    String? sort,
  }) async {
    try {
      return await _search(query, limit, sort);
    } on ApiException catch (e) {
      final code = e.statusCode;
      final canRetryWithoutSort = sort != null && code != null && code != 429;
      if (!canRetryWithoutSort) rethrow;
      return _search(query, limit, null);
    }
  }

  Future<WorkDetails> fetchWorkDetails(String workId) async {
    final json = await _getJson(Uri.https(_host, '/works/$workId.json'));
    try {
      return WorkDetails.fromJson(json);
    } catch (_) {
      throw const ApiException('Unexpected response from the server.');
    }
  }

  Future<List<Book>> _search(String query, int limit, String? sort) async {
    final uri = Uri.https(_host, '/search.json', {
      'q': query,
      'fields': _searchFields,
      'limit': '$limit',
      if (sort != null) 'sort': sort,
    });

    final json = await _getJson(uri);

    try {
      final docs = json['docs'];
      if (docs is! List) return [];

      final books = <Book>[];
      for (final doc in docs) {
        if (doc is Map<String, dynamic>) {
          final book = Book.fromSearchJson(doc);
          if (book.coverId != null && book.id.isNotEmpty) {
            books.add(book);
          }
        }
      }
      return books;
    } catch (_) {
      throw const ApiException('Unexpected response from the server.');
    }
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    var response = await _get(uri);

    var attempt = 0;
    while (_retryableStatuses.contains(response.statusCode) &&
        attempt < _maxRetries) {
      attempt++;
      await Future<void>.delayed(Duration(seconds: attempt));
      response = await _get(uri);
    }

    if (response.statusCode != 200) {
      throw ApiException(
        'Server error (${response.statusCode}).',
        statusCode: response.statusCode,
      );
    }

    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
    }
    throw const ApiException('Unexpected response from the server.');
  }

  Future<http.Response> _get(Uri uri) async {
    try {
      return await _client
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const ApiException('The server took too long to respond.');
    } catch (_) {
      throw const ApiException('No internet connection.');
    }
  }
}