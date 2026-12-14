import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/orders_provider.dart';
import '../theme/app_theme.dart';
import '../utils/navigation.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/empty_state.dart';
import '../widgets/order_line_tile.dart';

class PurchasesScreen extends StatelessWidget {
  const PurchasesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final orders = context.watch<OrdersProvider>().orders;

    final Widget body;
    if (orders.isEmpty) {
      body = EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'No purchases yet',
        message: 'Books you buy will appear here.',
        actionLabel: 'Browse books',
        onAction: () => goToTab(context, 0),
      );
    } else {
      body = ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: orders.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final order = orders[index];

          return Card(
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
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Order ${order.id}',
                          style: text.titleMedium,
                        ),
                      ),
                      Text(order.dateLabel, style: text.bodySmall),
                    ],
                  ),
                  const SizedBox(height: 8),
                  for (final line in order.lines)
                    OrderLineTile(
                      line: line,
                      onTap: line.book == null
                          ? null
                          : () => openBook(
                                context,
                                line.book!,
                                'order-${order.id}-${line.book!.id}',
                              ),
                    ),
                  Divider(color: c.border),
                  Row(
                    children: [
                      Expanded(child: Text('Total', style: text.bodySmall)),
                      Text(
                        order.totalLabel,
                        style: text.titleMedium?.copyWith(color: c.primary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Previous Purchases')),
      body: body,
      bottomNavigationBar: const AppBottomNav(),
    );
  }
}