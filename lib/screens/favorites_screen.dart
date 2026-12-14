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

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  void _remove(BuildContext context, Book book) {
    final favorites = context.read<FavoritesProvider>();
    final index = favorites.indexOf(book.id);
    favorites.remove(book.id);

    showUndoSnackBar(
      context,
      message: 'Removed from favorites',
      onUndo: () => favorites.restore(book, index),
    );
  }

  void _moveToPending(BuildContext context, Book book) {
    context.read<FavoritesProvider>().remove(book.id);
    context.read<PendingProvider>().add(book);
    showAppSnackBar(context, 'Moved to Pending');
  }

  @override
  Widget build(BuildContext context) {
    final loggedIn = context.watch<AuthProvider>().isLoggedIn;
    final books = context.watch<FavoritesProvider>().books;

    final Widget body;
    if (!loggedIn) {
      body = EmptyState(
        icon: Icons.favorite_border,
        title: 'Sign in to see your favorites',
        message: 'Your favorite books are saved to your account.',
        actionLabel: 'Sign in',
        onAction: () => requireLogin(context),
      );
    } else if (books.isEmpty) {
      body = const EmptyState(
        icon: Icons.favorite_border,
        title: 'No favorites yet',
        message: 'Tap the heart on a book to add it here.',
      );
    } else {
      body = SavedBooksList(
        books: books,
        heroPrefix: 'fav',
        moveLabel: 'Move to Pending',
        onRemove: (book) => _remove(context, book),
        onMove: (book) => _moveToPending(context, book),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
        actions: const [ProfileAvatar()],
      ),
      body: body,
    );
  }
}