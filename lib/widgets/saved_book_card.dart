import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';
import '../utils/book_actions.dart';
import 'book_cover.dart';

class SavedBookCard extends StatelessWidget {
  const SavedBookCard({
    super.key,
    required this.book,
    required this.heroTag,
    required this.onOpen,
    required this.onRemove,
    required this.moveLabel,
    required this.onMove,
  });

  final Book book;
  final String heroTag;
  final VoidCallback onOpen;
  final VoidCallback onRemove;
  final String moveLabel;
  final VoidCallback onMove;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final c = AppColors.of(context);
    final inCart = context.watch<CartProvider>().contains(book.id);

    return Card(
      margin: EdgeInsets.zero,
      color: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 2,
      shadowColor: c.shadow,
      shape: AppTheme.cardShape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 84,
                height: 120,
                child: Hero(
                  tag: heroTag,
                  child: BookCover(url: book.coverUrl),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        if (book.hasRating) ...[
                          Icon(Icons.star_rounded, size: 16, color: c.star),
                          const SizedBox(width: 4),
                          Text(book.ratingLabel, style: text.bodySmall),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: Text(
                            book.primaryGenre,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodySmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      book.priceLabel,
                      style: text.titleMedium?.copyWith(color: c.primary),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        ElevatedButton.icon(
                          onPressed:
                              inCart ? null : () => addToCart(context, book),
                          icon: Icon(
                            inCart ? Icons.check : Icons.shopping_cart_outlined,
                            size: 14,
                          ),
                          label: Text(inCart ? 'In cart' : 'Add to Cart'),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(0, 34),
                            padding:
                                const EdgeInsets.symmetric(horizontal: 12),
                            textStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: onMove,
                          style: TextButton.styleFrom(
                            foregroundColor: c.primary,
                            minimumSize: const Size(0, 34),
                            padding:
                                const EdgeInsets.symmetric(horizontal: 8),
                            textStyle: const TextStyle(fontSize: 12),
                          ),
                          child: Text(moveLabel),
                        ),
                        TextButton.icon(
                          onPressed: onRemove,
                          icon: const Icon(Icons.delete_outline, size: 16),
                          label: const Text('Remove'),
                          style: TextButton.styleFrom(
                            foregroundColor: c.muted,
                            minimumSize: const Size(0, 34),
                            padding:
                                const EdgeInsets.symmetric(horizontal: 8),
                            textStyle: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}