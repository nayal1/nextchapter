import 'package:flutter/material.dart';

import '../models/book.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/book_cover.dart';
import '../widgets/favorite_button.dart';
import '../widgets/tag_chip.dart';

class BookDetailScreen extends StatelessWidget {
  const BookDetailScreen({
    super.key,
    required this.book,
    required this.heroTag,
  });

  final Book book;
  final String heroTag; 

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('NextChapter')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(context),
            const SizedBox(height: 24),
            _buildDetailsCard(context),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNav(),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 600;

        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 240, child: _buildCover(context)),
              const SizedBox(width: 24),
              Expanded(child: _buildInfo(context)),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: SizedBox(width: 220, child: _buildCover(context))),
            const SizedBox(height: 20),
            _buildInfo(context),
          ],
        );
      },
    );
  }

  Widget _buildCover(BuildContext context) {
    final c = AppColors.of(context);

    return Stack(
      children: [
        AspectRatio(
          aspectRatio: 2 / 3,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: c.shadow,
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Hero(
              tag: heroTag,
              child: BookCover(url: book.coverUrl),
            ),
          ),
        ),
        Positioned(
          top: 10,
          right: 10,
          child: FavoriteButton(
            onChanged: (isFavorite) => _showMessage(
              context,
              isFavorite ? 'Added to favorites' : 'Removed from favorites',
            ),
          ),
        ),
        if (book.hasRating)
          Positioned(
            left: 10,
            bottom: 10,
            child: _RatingBadge(label: book.ratingLabel),
          ),
      ],
    );
  }

  Widget _buildInfo(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final c = AppColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(book.title, style: text.headlineMedium),
        const SizedBox(height: 4),
        Text(
          'by ${book.author}',
          style: text.bodyMedium?.copyWith(color: c.muted),
        ),
        if (book.hasRating) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.star_rounded, size: 18, color: c.star),
              const SizedBox(width: 4),
              Text(book.ratingLabel, style: text.titleMedium),
              const SizedBox(width: 6),
              Text('(${book.ratingsCount} ratings)', style: text.bodySmall),
            ],
          ),
        ],
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [for (final genre in book.genres) TagChip(genre)],
        ),
        const SizedBox(height: 16),
        Text(book.teaser, style: text.bodyMedium),
        const SizedBox(height: 16),
        Text(
          book.priceLabel,
          style: text.headlineMedium?.copyWith(fontSize: 28),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            OutlinedButton(
              onPressed: () => _showMessage(context, 'Pending is coming soon'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: EdgeInsets.zero,
              ),
              child: Icon(Icons.bookmark_border, color: c.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _showMessage(context, 'Cart is coming soon'),
                icon: const Icon(Icons.shopping_cart_outlined, size: 18),
                label: const Text('Add to Cart'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDetailsCard(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final c = AppColors.of(context);

    return Card(
      margin: EdgeInsets.zero,
      color: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 2,
      shadowColor: c.shadow,
      shape: AppTheme.cardShape,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Book Details', style: text.titleMedium),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _DetailItem('Year', '${book.year ?? '-'}')),
                Expanded(child: _DetailItem('Pages', '${book.pages ?? '-'}')),
                Expanded(
                  child: _DetailItem('Ratings', '${book.ratingsCount}'),
                ),
                const Expanded(child: _DetailItem('Language', 'English')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RatingBadge extends StatelessWidget {
  const _RatingBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: c.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: 16, color: c.star),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: 13,
                ),
          ),
        ],
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  const _DetailItem(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: text.bodySmall),
        const SizedBox(height: 2),
        Text(
          value,
          style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}