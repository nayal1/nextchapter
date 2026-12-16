import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../providers/cart_provider.dart';
import '../providers/pending_provider.dart';
import '../theme/app_theme.dart';
import '../utils/book_actions.dart';
import '../utils/navigation.dart';
import '../widgets/app_bottom_nav.dart';

class PreviewScreen extends StatefulWidget {
  const PreviewScreen({super.key, required this.book});

  final Book book;

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  static const _pageCount = 5;

  static const _pages = [
    [
      'The morning began the way most mornings did in the old harbour town: '
          'with fog, the smell of salt and the slow clatter of shutters. Mara '
          'carried her coffee to the window and watched the lamplighter, who '
          'no longer had any lamps to light, walk his usual route anyway.',
      'She had promised herself that today would be different. The letter on '
          'the table, unopened since Tuesday, seemed to disagree.',
    ],
    [
      'By noon the fog had lifted and the town looked freshly washed. Mara '
          'folded the letter into her coat pocket and walked toward the '
          'market, where the stalls were already crowded with people arguing '
          'happily about prices they would eventually agree on.',
      'Near the bread seller she noticed a stranger studying the same '
          'crooked clock tower she had passed every day of her life. He '
          'seemed to be counting something, though his lips did not move.',
    ],
    [
      '"You are looking at it wrong," the stranger said without turning '
          'around. "Everyone does. The clock is not meant to tell the time. '
          'It is meant to tell you when to stop."',
      'Mara laughed, because that was easier than answering. Yet the words '
          'followed her down the narrow street, settling into the quiet '
          'corners of her mind like dust in a library.',
    ],
    [
      'That evening she finally opened the letter. It was short, written in '
          'a careful hand, and it contained a single line and an address she '
          'did not recognise. The line read: Come before the tide turns.',
      'She read it three times, then set it beside the lamp and watched the '
          'flame bend in the draught from the window. Somewhere below, the '
          'harbour bell began to ring.',
    ],
    [
      'She did not remember deciding to leave. One moment she was standing '
          'in her kitchen; the next she was on the stairs, coat buttoned '
          'wrongly, a lantern swinging from her hand. The street was empty '
          'and strangely bright.',
      'At the end of the lane stood a door that had never been there '
          'before. Mara took a breath, reached for the handle, and the first '
          'chapter of her story quietly came to an end.',
    ],
  ];

  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    _controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final book = widget.book;

    final inCart = context.watch<CartProvider>().contains(book.id);
    final isSaved = context.watch<PendingProvider>().contains(book.id);

    return Scaffold(
      appBar: AppBar(title: const Text('Preview')),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: (_page + 1) / _pageCount,
            minHeight: 3,
            color: c.accent,
            backgroundColor: c.chip,
          ),
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: _pageCount,
              onPageChanged: (index) => setState(() => _page = index),
              itemBuilder: (context, index) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (index == 0) ...[
                        Text(book.title, style: text.headlineMedium),
                        const SizedBox(height: 4),
                        Text(
                          'by ${book.author}',
                          style: text.bodyMedium?.copyWith(color: c.muted),
                        ),
                        const SizedBox(height: 20),
                        Text('Chapter One', style: text.titleLarge),
                        const SizedBox(height: 12),
                      ],
                      for (final paragraph in _pages[index])
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Text(
                            paragraph,
                            style: text.bodyLarge?.copyWith(height: 1.7),
                          ),
                        ),
                      if (index == _pageCount - 1) ...[
                        const SizedBox(height: 8),
                        Card(
                          margin: EdgeInsets.zero,
                          color: c.chip,
                          elevation: 0,
                          shape: AppTheme.cardShape,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'That is the end of the preview',
                                  style: text.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Sample text for demonstration. '
                                  'Add the book to your cart or save it '
                                  'for later.',
                                  style: text.bodySmall,
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    ElevatedButton.icon(
                                      onPressed: inCart
                                          ? () => goToTab(context, 4)
                                          : () => addToCart(context, book),
                                      icon: Icon(
                                        inCart
                                            ? Icons.check
                                            : Icons.shopping_cart_outlined,
                                        size: 18,
                                      ),
                                      label: Text(
                                        inCart
                                            ? 'In cart · View'
                                            : 'Add to Cart · ${book.priceLabel}',
                                      ),
                                    ),
                                    OutlinedButton.icon(
                                      onPressed: () =>
                                          toggleSaved(context, book),
                                      icon: Icon(
                                        isSaved
                                            ? Icons.bookmark
                                            : Icons.bookmark_border,
                                        size: 18,
                                      ),
                                      label: Text(
                                        isSaved ? 'Saved' : 'Save for later',
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: _page == 0 ? null : () => _goTo(_page - 1),
                  icon: const Icon(Icons.chevron_left),
                ),
                Text('Page ${_page + 1} of $_pageCount', style: text.bodySmall),
                IconButton(
                  onPressed:
                      _page == _pageCount - 1 ? null : () => _goTo(_page + 1),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(),
    );
  }
}