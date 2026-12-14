import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/review.dart';
import '../providers/auth_provider.dart';
import '../providers/reviews_provider.dart';
import '../theme/app_theme.dart';
import '../utils/auth_guard.dart';
import '../utils/snackbars.dart';

class ReviewsSection extends StatefulWidget {
  const ReviewsSection({super.key, required this.bookId});

  final String bookId;

  @override
  State<ReviewsSection> createState() => _ReviewsSectionState();
}

class _ReviewsSectionState extends State<ReviewsSection> {
  final _controller = TextEditingController();
  int _rating = 0;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _post() async {
    final text = _controller.text.trim();

    if (_rating == 0) {
      setState(() => _error = 'Please choose a rating.');
      return;
    }
    if (text.isEmpty) {
      setState(() => _error = 'Write a few words about the book.');
      return;
    }
    if (!await requireLogin(context)) return;
    if (!mounted) return;

    final auth = context.read<AuthProvider>();
    context.read<ReviewsProvider>().add(
          widget.bookId,
          Review(
            author: auth.displayName,
            rating: _rating,
            text: text,
            createdAt: DateTime.now(),
          ),
        );

    FocusScope.of(context).unfocus();
    setState(() {
      _rating = 0;
      _error = null;
      _controller.clear();
    });
    showAppSnackBar(context, 'Thanks for your review!');
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final reviews = context.watch<ReviewsProvider>().forBook(widget.bookId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Reviews', style: text.titleLarge),
        const SizedBox(height: 12),
        Card(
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
                Text('Your rating', style: text.bodySmall),
                const SizedBox(height: 4),
                Row(
                  children: [
                    for (var i = 1; i <= 5; i++)
                      GestureDetector(
                        onTap: () => setState(() {
                          _rating = i;
                          _error = null;
                        }),
                        child: Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: Icon(
                            i <= _rating
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            size: 32,
                            color: i <= _rating ? c.star : c.muted,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _controller,
                  minLines: 3,
                  maxLines: 5,
                  style: text.bodyMedium,
                  onChanged: (_) {
                    if (_error != null) setState(() => _error = null);
                  },
                  decoration: InputDecoration(
                    hintText: 'Share your thoughts about this book...',
                    hintStyle: TextStyle(color: c.muted, fontSize: 14),
                    filled: true,
                    fillColor: c.chip,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    style: text.bodySmall?.copyWith(color: c.heart),
                  ),
                ],
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: _post,
                    child: const Text('Post Review'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (reviews.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'No reviews yet. Be the first to share your thoughts!',
              style: text.bodySmall,
            ),
          )
        else
          for (final review in reviews)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ReviewCard(review: review),
            ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;

    return Card(
      margin: EdgeInsets.zero,
      color: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 1,
      shadowColor: c.shadow,
      shape: AppTheme.cardShape,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: c.chip,
              child: Text(
                review.author.isEmpty ? '?' : review.author[0].toUpperCase(),
                style: TextStyle(color: c.primary),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(review.author, style: text.titleMedium),
                      ),
                      Text(review.dateLabel, style: text.bodySmall),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      for (var i = 1; i <= 5; i++)
                        Icon(
                          i <= review.rating
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          size: 16,
                          color: i <= review.rating ? c.star : c.muted,
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(review.text, style: text.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}