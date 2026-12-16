import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../models/work_details.dart';
import '../providers/books_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/pending_provider.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../utils/book_actions.dart';
import '../utils/navigation.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/book_gallery.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/reviews_section.dart';
import '../widgets/similar_books_section.dart';
import '../widgets/tag_chip.dart';
import 'preview_screen.dart';

class BookDetailScreen extends StatefulWidget {
  const BookDetailScreen({
    super.key,
    required this.book,
    required this.heroTag,
  });

  final Book book;
  final String heroTag; 

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  late Future<WorkDetails> _detailsFuture;

  Book get book => widget.book;

  @override
  void initState() {
    super.initState();
    _detailsFuture = _loadDetails();
  }

  Future<WorkDetails> _loadDetails() =>
      context.read<BooksProvider>().getDetails(book.id);

  void _retry() => setState(() => _detailsFuture = _loadDetails());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NextChapter'),
        actions: const [ProfileAvatar()],
      ),
      body: FutureBuilder<WorkDetails>(
        future: _detailsFuture,
        builder: (context, snapshot) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(context, snapshot),
                const SizedBox(height: 24),
                _buildDetailsCard(context),
                const SizedBox(height: 28),
                SimilarBooksSection(book: book),
                const SizedBox(height: 28),
                ReviewsSection(bookId: book.id),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: const AppBottomNav(),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    AsyncSnapshot<WorkDetails> snapshot,
  ) {
    final gallery = BookGallery(
      book: book,
      coverIds: snapshot.data?.coverIds ?? const [],
      heroTag: widget.heroTag,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 600;

        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 240, child: gallery),
              const SizedBox(width: 24),
              Expanded(child: _buildInfo(context, snapshot)),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: SizedBox(width: 220, child: gallery)),
            const SizedBox(height: 20),
            _buildInfo(context, snapshot),
          ],
        );
      },
    );
  }

  Widget _buildInfo(BuildContext context, AsyncSnapshot<WorkDetails> snapshot) {
    final text = Theme.of(context).textTheme;
    final c = AppColors.of(context);

    final inCart = context.watch<CartProvider>().contains(book.id);
    final isSaved = context.watch<PendingProvider>().contains(book.id);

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
        _buildDescription(context, snapshot),
        const SizedBox(height: 16),
        Text(
          book.priceLabel,
          style: text.headlineMedium?.copyWith(fontSize: 28),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            OutlinedButton(
              onPressed: () => toggleSaved(context, book),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: EdgeInsets.zero,
              ),
              child: Icon(
                isSaved ? Icons.bookmark : Icons.bookmark_border,
                color: c.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: inCart
                    ? () => goToTab(context, 4)
                    : () => addToCart(context, book),
                icon: Icon(
                  inCart ? Icons.check : Icons.shopping_cart_outlined,
                  size: 18,
                ),
                label: Text(inCart ? 'In cart · View' : 'Add to Cart'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => PreviewScreen(book: book)),
          ),
          icon: const Icon(Icons.menu_book_outlined, size: 18),
          label: const Text('Read Preview'),
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
        ),
      ],
    );
  }

  Widget _buildDescription(
    BuildContext context,
    AsyncSnapshot<WorkDetails> snapshot,
  ) {
    final text = Theme.of(context).textTheme;
    final c = AppColors.of(context);

    if (snapshot.connectionState != ConnectionState.done) {
      return Row(
        children: [
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 10),
          Text('Loading description...', style: text.bodySmall),
        ],
      );
    }

    if (snapshot.hasError) {
      final error = snapshot.error;
      final message =
          error is ApiException ? error.message : 'Could not load details.';

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(book.teaser, style: text.bodyMedium),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.cloud_off_outlined, size: 16, color: c.muted),
              const SizedBox(width: 6),
              Expanded(child: Text(message, style: text.bodySmall)),
              TextButton(onPressed: _retry, child: const Text('Retry')),
            ],
          ),
        ],
      );
    }

    final description = snapshot.data?.description ?? '';
    return Text(
      description.isNotEmpty ? description : book.teaser,
      style: text.bodyMedium,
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