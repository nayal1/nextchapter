import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/secret_pick.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';
import '../utils/book_actions.dart';
import 'tag_chip.dart';

class SecretBookBanner extends StatelessWidget {
  const SecretBookBanner({super.key, required this.pick});

  final SecretPick? pick;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final cart = context.watch<CartProvider>();

    final current = pick;
    if (current == null) {
      return Card(
        margin: EdgeInsets.zero,
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 2,
        shadowColor: c.shadow,
        shape: AppTheme.cardShape,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.auto_awesome, size: 32, color: c.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'You have discovered all secret books!',
                      style: text.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text('New mysteries are coming soon.',
                        style: text.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    final inCart = cart.contains('secret-${current.id}');

    return Card(
      margin: EdgeInsets.zero,
      color: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 2,
      shadowColor: c.shadow,
      shape: AppTheme.cardShape,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          child: Row(
            key: ValueKey(current.id),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 84,
                height: 120,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [c.primary, c.accent],
                  ),
                ),
                child: Icon(
                  Icons.help_outline_rounded,
                  size: 40,
                  color: c.onPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Mystery Book', style: text.titleMedium),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        TagChip(current.genre),
                        TagChip('Age ${current.ageRating}'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      current.teaser,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          current.priceLabel,
                          style: text.titleMedium?.copyWith(color: c.primary),
                        ),
                        ElevatedButton.icon(
                          onPressed: inCart
                              ? null
                              : () => addSecretToCart(context, current),
                          icon: Icon(
                            inCart ? Icons.check : Icons.shopping_cart_outlined,
                            size: 14,
                          ),
                          label: Text(inCart ? 'In cart' : 'Add'),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(0, 34),
                            padding:
                                const EdgeInsets.symmetric(horizontal: 12),
                            textStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'The title is revealed after purchase. '
                      'Pull down to see another one.',
                      style: text.bodySmall?.copyWith(
                        fontSize: 11,
                        color: c.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}