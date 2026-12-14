import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../providers/auth_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/pending_provider.dart';
import '../utils/auth_guard.dart';
import '../utils/snackbars.dart';
import '../widgets/empty_state.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/saved_books_list.dart';

class PendingScreen extends StatelessWidget {
  const PendingScreen({super.key});

  void _remove(BuildContext context, Book book) {
    final pending = context.read<PendingProvider>();
    final index = pending.indexOf(book.id);
    pending.remove(book.id);

    showUndoSnackBar(
      context,
      message: 'Removed from pending',
      onUndo: () => pending.restore(book, index),
    );
  }

  void _moveToFavorites(BuildContext context, Book book) {
    context.read<PendingProvider>().remove(book.id);
    context.read<FavoritesProvider>().add(book);
    showAppSnackBar(context, 'Moved to Favorites');
  }

  @override
  Widget build(BuildContext context) {
    final loggedIn = context.watch<AuthProvider>().isLoggedIn;
    final books = context.watch<PendingProvider>().books;

    final Widget body;
    if (!loggedIn) {
      body = EmptyState(
        icon: Icons.bookmark_border,
        title: 'Sign in to see your pending list',
        message: 'Books you save for later are kept in your account.',
        actionLabel: 'Sign in',
        onAction: () => requireLogin(context),
      );
    } else if (books.isEmpty) {
      body = const EmptyState(
        icon: Icons.bookmark_border,
        title: 'Nothing saved yet',
        message: 'Save books here to come back to them before buying.',
      );
    } else {
      body = SavedBooksList(
        books: books,
        heroPrefix: 'pen',
        moveLabel: 'Move to Favorites',
        onRemove: (book) => _remove(context, book),
        onMove: (book) => _moveToFavorites(context, book),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pending'),
        actions: const [ProfileAvatar()],
      ),
      body: body,
    );
  }
}