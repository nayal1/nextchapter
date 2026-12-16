import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/search_provider.dart';
import '../theme/app_theme.dart';
import '../utils/navigation.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/book_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_view.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const _suggestions = [
    'Fantasy',
    'Detective',
    'Space',
    'Habits',
    'Ancient Rome',
    'Poetry',
  ];

  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: context.read<SearchProvider>().query,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search(String value) {
    FocusScope.of(context).unfocus();
    context.read<SearchProvider>().search(value);
  }

  void _clear() {
    _controller.clear();
    context.read<SearchProvider>().search('');
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final search = context.watch<SearchProvider>();

    final Widget body = switch (search.status) {
      SearchStatus.idle => _buildIdle(context),
      SearchStatus.loading =>
        const Center(child: CircularProgressIndicator()),
      SearchStatus.error => ErrorView(
          message: search.errorMessage,
          onRetry: () => context.read<SearchProvider>().retry(),
        ),
      SearchStatus.success => search.results.isEmpty
          ? EmptyState(
              icon: Icons.search_off,
              title: 'No results',
              message: 'Nothing found for "${search.query}". '
                  'Try another title, author or genre.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: search.results.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final book = search.results[index];
                final tag = 'srch-${book.id}';
                return BookCard(
                  book: book,
                  heroTag: tag,
                  onTap: () => openBook(context, book, tag),
                );
              },
            ),
    };

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onSubmitted: _search,
          style: text.bodyMedium,
          decoration: InputDecoration(
            hintText: 'Search books, authors, genres...',
            hintStyle: TextStyle(color: c.muted, fontSize: 14),
            border: InputBorder.none,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Clear',
            onPressed: _clear,
            icon: const Icon(Icons.close),
          ),
          IconButton(
            tooltip: 'Search',
            onPressed: () => _search(_controller.text),
            icon: const Icon(Icons.search),
          ),
        ],
      ),
      body: body,
      bottomNavigationBar: const AppBottomNav(),
    );
  }

  Widget _buildIdle(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text('Try searching for', style: text.titleMedium),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final suggestion in _suggestions)
              ActionChip(
                label: Text(suggestion),
                onPressed: () {
                  _controller.text = suggestion;
                  _search(suggestion);
                },
              ),
          ],
        ),
      ],
    );
  }
}