import 'package:flutter/material.dart';

import '../models/book.dart';
import '../theme/app_theme.dart';
import 'book_cover.dart';
import 'favorite_button.dart';

class BookGallery extends StatefulWidget {
  const BookGallery({
    super.key,
    required this.book,
    required this.coverIds,
    required this.heroTag,
  });

  final Book book;
  final List<int> coverIds; 
  final String heroTag;

  @override
  State<BookGallery> createState() => _BookGalleryState();
}

class _BookGalleryState extends State<BookGallery> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<int> get _ids {
    final ids = <int>[];
    final main = widget.book.coverId;
    if (main != null) ids.add(main);
    for (final id in widget.coverIds) {
      if (!ids.contains(id)) ids.add(id);
    }
    return ids;
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final ids = _ids;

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
            child: ids.isEmpty
                ? Hero(
                    tag: widget.heroTag,
                    child: const BookCover(url: null),
                  )
                : PageView.builder(
                    controller: _controller,
                    itemCount: ids.length,
                    onPageChanged: (index) => setState(() => _page = index),
                    itemBuilder: (context, index) {
                      final cover = BookCover(
                        url: Book.coverUrlFor(ids[index], size: 'L'),
                        // Пока грузится большая, показываем уже загруженную маленькую.
                        previewUrl: Book.coverUrlFor(ids[index], size: 'M'),
                      );
                      // Hero только у первой страницы.
                      return index == 0
                          ? Hero(tag: widget.heroTag, child: cover)
                          : cover;
                    },
                  ),
          ),
        ),
        Positioned(
          top: 10,
          right: 10,
          child: FavoriteButton(book: widget.book),
        ),
        if (widget.book.hasRating)
          Positioned(
            top: 10,
            left: 10,
            child: _RatingBadge(label: widget.book.ratingLabel),
          ),
        if (ids.length > 1)
          Positioned(
            bottom: 10,
            left: 0,
            right: 0,
            child: Center(child: _Dots(count: ids.length, index: _page)),
          ),
      ],
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black38,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == index ? 16 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: i == index ? Colors.white : Colors.white54,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
        ],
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