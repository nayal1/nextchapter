import 'package:flutter/material.dart';

import '../models/order.dart';
import '../theme/app_theme.dart';
import 'book_cover.dart';

class OrderLineTile extends StatelessWidget {
  const OrderLineTile({super.key, required this.line, this.onTap});

  final OrderLine line;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final c = AppColors.of(context);
    final book = line.book;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 48,
              height: 72,
              child: book != null
                  ? BookCover(url: book.coverUrl, radius: 8)
                  : DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: c.chip,
                      ),
                      child: Icon(Icons.help_outline_rounded, color: c.accent),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    line.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    line.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall,
                  ),
                  if (line.quantity > 1) ...[
                    const SizedBox(height: 2),
                    Text(
                      '${line.quantity} × ${line.priceLabel}',
                      style: text.bodySmall,
                    ),
                  ],
                  if (line.wasSecret) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.auto_awesome, size: 14, color: c.accent),
                        const SizedBox(width: 4),
                        Text(
                          'Secret book',
                          style: text.bodySmall?.copyWith(color: c.accent),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              line.totalLabel,
              style: text.titleMedium?.copyWith(color: c.primary),
            ),
          ],
        ),
      ),
    );
  }
}