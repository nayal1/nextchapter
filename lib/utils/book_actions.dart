import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../models/secret_pick.dart';
import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/pending_provider.dart';
import 'auth_guard.dart';
import 'snackbars.dart';

Future<void> toggleFavorite(BuildContext context, Book book) async {
  if (!await requireLogin(context)) return;
  if (!context.mounted) return;

  final favorites = context.read<FavoritesProvider>();
  final index = favorites.indexOf(book.id);

  if (index == -1) {
    favorites.add(book);
    showAppSnackBar(context, 'Added to favorites');
  } else {
    favorites.remove(book.id);
    showUndoSnackBar(
      context,
      message: 'Removed from favorites',
      onUndo: () => favorites.restore(book, index),
    );
  }
}

Future<void> toggleSaved(BuildContext context, Book book) async {
  if (!await requireLogin(context)) return;
  if (!context.mounted) return;

  final pending = context.read<PendingProvider>();
  final index = pending.indexOf(book.id);

  if (index == -1) {
    pending.add(book);
    showAppSnackBar(context, 'Saved for later');
  } else {
    pending.remove(book.id);
    showUndoSnackBar(
      context,
      message: 'Removed from pending',
      onUndo: () => pending.restore(book, index),
    );
  }
}

Future<void> addToCart(BuildContext context, Book book) async {
  if (!await requireLogin(context)) return;
  if (!context.mounted) return;

  final added = context.read<CartProvider>().add(book);
  showAppSnackBar(context, added ? 'Added to cart' : 'Already in your cart');
}

Future<void> addSecretToCart(BuildContext context, SecretPick pick) async {
  if (!await requireLogin(context)) return;
  if (!context.mounted) return;

  final added = context.read<CartProvider>().addSecret(pick);
  showAppSnackBar(
    context,
    added ? 'Secret book added to cart' : 'Already in your cart',
  );
}