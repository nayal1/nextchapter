import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../providers/favorites_provider.dart';
import '../theme/app_theme.dart';
import '../utils/book_actions.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.book, this.size = 22});

  final Book book;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isFavorite = context.watch<FavoritesProvider>().contains(book.id);

    return Material(
      color: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 2,
      shadowColor: c.shadow,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => toggleFavorite(context, book),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              key: ValueKey(isFavorite),
              size: size,
              color: isFavorite ? c.heart : c.primary,
            ),
          ),
        ),
      ),
    );
  }
}