import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../services/api_service.dart';
import '../utils/genre_queries.dart';
import '../utils/navigation.dart';
import 'book_cover_tile.dart';
import 'error_view.dart';
import 'section_header.dart';

class SimilarBooksSection extends StatefulWidget {
  const SimilarBooksSection({super.key, required this.book});

  final Book book;

  @override
  State<SimilarBooksSection> createState() => _SimilarBooksSectionState();
}

class _SimilarBooksSectionState extends State<SimilarBooksSection> {
  late Future<List<Book>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Book>> _load() async {
    final api = context.read<ApiService>();
    final books = await api.searchBooks(
      genreQuery(widget.book.primaryGenre),
      limit: 12,
      sort: 'readinglog',
    );
    return books.where((b) => b.id != widget.book.id).take(8).toList();
  }

  void _retry() => setState(() => _future = _load());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Book>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox(
            height: 120,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          final error = snapshot.error;
          return ErrorView(
            compact: true,
            message: error is ApiException
                ? error.message
                : 'Could not load similar books.',
            onRetry: _retry,
          );
        }

        final books = snapshot.data ?? const <Book>[];
        if (books.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(title: 'You May Also Like'),
            SizedBox(
              height: 292,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: books.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final book = books[index];
                  final tag = 'sim-${book.id}';
                  return BookCoverTile(
                    book: book,
                    heroTag: tag,
                    onTap: () => openBook(context, book, tag),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}