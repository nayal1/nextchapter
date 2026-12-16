import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/cart_item.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';
import '../utils/auth_guard.dart';
import '../utils/navigation.dart';
import '../utils/snackbars.dart';
import '../widgets/book_cover.dart';
import '../widgets/empty_state.dart';
import '../widgets/profile_avatar.dart';
import 'payment_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  void _remove(BuildContext context, CartItem item) {
    final cart = context.read<CartProvider>();
    final index = cart.indexOf(item.id);
    cart.remove(item.id);

    showUndoSnackBar(
      context,
      message: 'Removed from cart',
      onUndo: () => cart.restore(item, index),
    );
  }

  void _checkout(BuildContext context, List<CartItem> items) {
    if (items.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PaymentScreen(items: List.of(items))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final loggedIn = context.watch<AuthProvider>().isLoggedIn;
    final cart = context.watch<CartProvider>();
    final items = cart.items;

    final Widget body;
    if (!loggedIn) {
      body = EmptyState(
        icon: Icons.shopping_cart_outlined,
        title: 'Sign in to see your cart',
        message: 'Your cart is saved to your account.',
        actionLabel: 'Sign in',
        onAction: () => requireLogin(context),
      );
    } else if (items.isEmpty) {
      body = EmptyState(
        icon: Icons.shopping_cart_outlined,
        title: 'Your cart is empty',
        message: 'Books you add will appear here.',
        actionLabel: 'Browse books',
        onAction: () => goToTab(context, 0),
      );
    } else {
      body = ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Row(
            children: [
              Checkbox(
                value: cart.allSelected,
                onChanged: (value) => context
                    .read<CartProvider>()
                    .setAllSelected(value ?? false),
              ),
              Text('Select all', style: text.bodyMedium),
              const Spacer(),
              Text(
                '${cart.selectedCount} of ${cart.count} selected',
                style: text.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 4),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _CartItemTile(
                item: item,
                onRemove: () => _remove(context, item),
                onBuy: () => _checkout(context, [item]),
              ),
            ),
          Center(
            child: TextButton(
              onPressed: () => goToTab(context, 0),
              child: const Text('Continue browsing'),
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Cart'),
        actions: const [ProfileAvatar()],
      ),
      body: body,
      bottomNavigationBar: loggedIn && items.isNotEmpty
          ? _SummaryBar(
              count: cart.selectedCount,
              total: cart.selectedTotal,
              onBuy: () => _checkout(
                context,
                context.read<CartProvider>().selectedItems,
              ),
            )
          : null,
    );
  }
}

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({
    required this.item,
    required this.onRemove,
    required this.onBuy,
  });

  final CartItem item;
  final VoidCallback onRemove;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final c = AppColors.of(context);
    final book = item.book; 
    final tag = 'cart-${item.id}';

    return Card(
      margin: EdgeInsets.zero,
      color: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 2,
      shadowColor: c.shadow,
      shape: AppTheme.cardShape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // Секретную книгу открыть нельзя: название скрыто до покупки.
        onTap: book == null ? null : () => openBook(context, book, tag),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 12, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: item.selected,
                onChanged: (_) =>
                    context.read<CartProvider>().toggleSelected(item.id),
              ),
              SizedBox(
                width: 64,
                height: 96,
                child: book == null
                    ? DecoratedBox(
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
                          size: 32,
                          color: c.onPrimary,
                        ),
                      )
                    : Hero(tag: tag, child: BookCover(url: book.coverUrl)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '\$${item.total.toStringAsFixed(2)}',
                          style: text.titleMedium?.copyWith(color: c.primary),
                        ),
                        if (item.quantity > 1)
                          Text(
                            '(\$${item.price.toStringAsFixed(2)} each)',
                            style: text.bodySmall,
                          ),
                      ],
                    ),
                    if (!item.isSecret) ...[
                      const SizedBox(height: 8),
                      _QuantityStepper(item: item),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        ElevatedButton(
                          onPressed: onBuy,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(0, 32),
                            padding:
                                const EdgeInsets.symmetric(horizontal: 12),
                            textStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          child: const Text('Buy Now'),
                        ),
                        TextButton.icon(
                          onPressed: onRemove,
                          icon: const Icon(Icons.delete_outline, size: 16),
                          label: const Text('Remove'),
                          style: TextButton.styleFrom(
                            foregroundColor: c.muted,
                            minimumSize: const Size(0, 32),
                            padding:
                                const EdgeInsets.symmetric(horizontal: 8),
                            textStyle: const TextStyle(fontSize: 12),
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
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final c = AppColors.of(context);
    final cart = context.read<CartProvider>();

    Widget button(IconData icon, VoidCallback? onPressed) => IconButton(
          onPressed: onPressed,
          icon: Icon(icon, size: 18),
          color: c.primary,
          padding: EdgeInsets.zero,
          visualDensity: VisualDensity.compact,
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
        );

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: c.border),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          button(
            Icons.remove,
            item.quantity > 1 ? () => cart.decrement(item.id) : null,
          ),
          SizedBox(
            width: 28,
            child: Text(
              '${item.quantity}',
              textAlign: TextAlign.center,
              style: text.titleMedium,
            ),
          ),
          button(
            Icons.add,
            item.quantity < CartProvider.maxQuantity
                ? () => cart.increment(item.id)
                : null,
          ),
        ],
      ),
    );
  }
}

class _SummaryBar extends StatelessWidget {
  const _SummaryBar({
    required this.count,
    required this.total,
    required this.onBuy,
  });

  final int count;
  final double total;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final c = AppColors.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Selected: $count', style: text.bodySmall),
                  Text(
                    'Subtotal: \$${total.toStringAsFixed(2)}',
                    style: text.titleMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: count == 0 ? null : onBuy,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 46),
                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              child: const Text('Buy Selected'),
            ),
          ],
        ),
      ),
    );
  }
}