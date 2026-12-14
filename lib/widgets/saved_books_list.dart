import 'package:flutter/material.dart';

import '../models/book.dart';
import '../utils/navigation.dart';
import 'saved_book_card.dart';

class SavedBooksList extends StatelessWidget {
  const SavedBooksList({
    super.key,
    required this.books,
    required this.heroPrefix,
    required this.moveLabel,
    required this.onRemove,
    required this.onMove,
  });

  final List<Book> books;
  final String heroPrefix;
  final String moveLabel;
  final void Function(Book book) onRemove;
  final void Function(Book book) onMove;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: books.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final book = books[index];
        final tag = '$heroPrefix-${book.id}';

        return SavedBookCard(
          book: book,
          heroTag: tag,
          onOpen: () => openBook(context, book, tag),
          onRemove: () => onRemove(book),
          moveLabel: moveLabel,
          onMove: () => onMove(book),
        );
      },
    );
  }
}