import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../providers/auth_provider.dart';
import '../providers/books_provider.dart';
import '../providers/recommendations_provider.dart';
import '../providers/secret_book_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';
import '../utils/navigation.dart';
import '../utils/snackbars.dart';
import '../widgets/book_card.dart';
import '../widgets/book_cover_tile.dart';
import '../widgets/error_view.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/secret_book_banner.dart';
import '../widgets/section_header.dart';
import 'search_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _refresh(BuildContext context) async {
    context.read<SecretBookProvider>().shuffle();

    final ok = await context.read<BooksProvider>().loadHome(silent: true);
    if (!ok && context.mounted) {
      showAppSnackBar(context, "Couldn't refresh. Showing saved results.");
    }
  }

  @override
  Widget build(BuildContext context) {
    final books = context.watch<BooksProvider>();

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
        actions: const [ProfileAvatar()],
      ),
      body: body,
    );
  }

  Widget _buildFeed(BuildContext context, BooksProvider books) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;

    final loggedIn = context.watch<AuthProvider>().isLoggedIn;
    final personalizedOn = context.watch<SettingsProvider>().personalized;
    final recommendations = context.watch<RecommendationsProvider>();
    final secretPick = context.watch<SecretBookProvider>().current;

    final usePersonal =
        loggedIn && personalizedOn && recommendations.books.isNotEmpty;
    final recommended = usePersonal
        ? recommendations.books
        : books.recommended.take(8).toList();
    final recommendedSubtitle = usePersonal
        ? 'Because you liked ${recommendations.basedOn.join(' & ')}'
        : 'Based on your reading taste';

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        TextField(
          readOnly: true,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const SearchScreen()),
          ),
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

        SectionHeader(
          title: 'Recommended for you',
          subtitle: recommendedSubtitle,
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
                  onTap: () => openBook(context, book, tag),
                );
              },
            ),
          ),
        const SizedBox(height: 28),

        const SectionHeader(
          title: 'Secret Book',
          subtitle: 'Choose the mood, not the title',
        ),
        SecretBookBanner(pick: secretPick),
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
              onTap: () => openBook(context, book, '$prefix-${book.id}'),
            ),
          ),
      ],
    );
  }
}