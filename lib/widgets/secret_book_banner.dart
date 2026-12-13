import 'package:flutter/material.dart';

import '../models/book.dart';
import '../theme/app_theme.dart';
import 'tag_chip.dart';

class SecretBookBanner extends StatelessWidget {
  const SecretBookBanner({
    super.key,
    required this.secretBook,
    required this.onTap,
  });

  final SecretBook secretBook;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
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
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 84,
              height: 120,
              decoration: BoxDecoration(
                color: c.primary,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: c.accent, width: 2),
              ),
              alignment: Alignment.center,
              child: Text(
                '?',
                style: text.headlineMedium?.copyWith(
                  fontSize: 44,
                  color: c.onPrimary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Surprise Book', style: text.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    secretBook.teaser,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      TagChip(secretBook.genre),
                      TagChip(secretBook.ageRating),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        secretBook.priceLabel,
                        style: text.titleMedium?.copyWith(color: c.primary),
                      ),
                      const Spacer(),
                      ElevatedButton.icon(
                        onPressed: onTap,
                        icon: const Icon(Icons.card_giftcard, size: 14),
                        label: const Text('Get it'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 34),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          textStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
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
    );
  }
}