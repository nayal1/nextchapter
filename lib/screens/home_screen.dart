import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/secret_books.dart';
import '../models/book.dart';
import '../providers/books_provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/book_card.dart';
import '../widgets/book_cover_tile.dart';
import '../widgets/error_view.dart';
import '../widgets/secret_book_banner.dart';
import '../widgets/section_header.dart';
import 'book_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openBook(BuildContext context, Book book, String heroTag) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BookDetailScreen(book: book, heroTag: heroTag),
      ),
    );
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _refresh(BuildContext context) async {
    final ok = await context.read<BooksProvider>().loadHome(silent: true);
    if (!ok && context.mounted) {
      _showMessage(context, "Couldn't refresh. Showing saved results.");
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final books = context.watch<BooksProvider>();
    final isDark = context.watch<ThemeProvider>().isDark;

    final Widget body = switch (books.status) {
      LoadStatus.loading => const Center(child: CircularProgressIndicator()),
      LoadStatus.error => ErrorView(
          message: books.errorMessage,
          onRetry: () => context.read<BooksProvider>().loadHome(),
        ),
      LoadStatus.success => RefreshIndicator(
          onRefresh: () => _refresh(context),
          child: _buildFeed(context, books),
        ),
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('NextChapter'),
        actions: [
          IconButton(
            tooltip: isDark ? 'Light theme' : 'Dark theme',
            onPressed: () => context.read<ThemeProvider>().toggle(),
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 4, right: 16),
            child: GestureDetector(
              onTap: () => _showMessage(context, 'Account is coming soon'),
              child: CircleAvatar(
                radius: 16,
                backgroundColor: c.primary,
                child: Text(
                  'JD',
                  style: TextStyle(color: c.onPrimary, fontSize: 12),
                ),
              ),
            ),
          ),
        ],
      ),
      body: body,
    );
  }

  Widget _buildFeed(BuildContext context, BooksProvider books) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final recommended = books.recommended.take(8).toList();

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        TextField(
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _showMessage(context, 'Search is coming soon'),
          style: text.bodyMedium,
          decoration: InputDecoration(
            hintText: 'Search books, authors, genres...',
            hintStyle: TextStyle(color: c.muted, fontSize: 14),
            prefixIcon: Icon(Icons.search, color: c.muted),
            filled: true,
            fillColor: c.chip,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildGenreChips(context, books),
        const SizedBox(height: 24),

        const SectionHeader(
          title: 'Recommended for you',
          subtitle: 'Based on your reading taste',
        ),
        if (recommended.isEmpty)
          Text('No books found', style: text.bodySmall)
        else
          SizedBox(
            height: 292,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: recommended.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final book = recommended[index];
                final tag = 'rec-${book.id}';
                return BookCoverTile(
                  book: book,
                  heroTag: tag,
                  onTap: () => _openBook(context, book, tag),
                );
              },
            ),
          ),
        const SizedBox(height: 28),

        const SectionHeader(
          title: 'Secret Book',
          subtitle: 'Choose the mood, not the title',
        ),
        SecretBookBanner(
          secretBook: mockSecretBook,
          onTap: () => _showMessage(context, 'Secret books are coming soon'),
        ),
        const SizedBox(height: 28),

        const SectionHeader(title: 'Top Selling'),
        _buildTopSelling(context, books),
        const SizedBox(height: 28),

        ..._buildSection(context, 'Popular in Fiction', books.fiction, 'fic'),
        ..._buildSection(
          context,
          'Business & Self-development',
          books.business,
          'biz',
        ),
        ..._buildSection(context, 'Fantasy & Sci-Fi', books.fantasy, 'fan'),
      ],
    );
  }

  Widget _buildGenreChips(BuildContext context, BooksProvider books) {
    final c = AppColors.of(context);

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: BooksProvider.genres.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final genre = BooksProvider.genres[index];
          final selected = genre == books.selectedGenre;

          return ChoiceChip(
            label: Text(genre),
            selected: selected,
            showCheckmark: false,
            selectedColor: c.primary,
            backgroundColor: c.chip,
            side: BorderSide.none,
            shape: const StadiumBorder(),
            labelStyle: TextStyle(
              fontSize: 13,
              color: selected ? c.onPrimary : c.ink,
            ),
            onSelected: (_) =>
                context.read<BooksProvider>().selectGenre(genre),
          );
        },
      ),
    );
  }

  Widget _buildTopSelling(BuildContext context, BooksProvider books) {
    return switch (books.topStatus) {
      LoadStatus.loading => const SizedBox(
          height: 140,
          child: Center(child: CircularProgressIndicator()),
        ),
      LoadStatus.error => ErrorView(
          compact: true,
          message: books.topError,
          onRetry: () => context.read<BooksProvider>().retryTop(),
        ),
      LoadStatus.success => books.topBooks.isEmpty
          ? Text(
              'No books found in this genre',
              style: Theme.of(context).textTheme.bodySmall,
            )
          : _bookList(context, books.topBooks.take(4).toList(), 'top'),
    };
  }

  List<Widget> _buildSection(
    BuildContext context,
    String title,
    List<Book> books,
    String prefix,
  ) {
    if (books.isEmpty) return const [];

    return [
      SectionHeader(title: title),
      _bookList(context, books.take(3).toList(), prefix),
      const SizedBox(height: 28),
    ];
  }

  Widget _bookList(BuildContext context, List<Book> books, String prefix) {
    return Column(
      children: [
        for (final book in books)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: BookCard(
              book: book,
              heroTag: '$prefix-${book.id}',
              onTap: () => _openBook(context, book, '$prefix-${book.id}'),
            ),
          ),
      ],
    );
  }
}