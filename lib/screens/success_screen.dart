import 'package:flutter/material.dart';

import '../models/order.dart';
import '../theme/app_theme.dart';
import '../utils/navigation.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/order_line_tile.dart';
import 'purchases_screen.dart';

class SuccessScreen extends StatelessWidget {
  const SuccessScreen({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final secretLines = order.lines.where((line) => line.wasSecret).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order placed'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Icon(Icons.check_circle_rounded, size: 72, color: c.accent),
          const SizedBox(height: 12),
          Text(
            'Thank you for your order!',
            textAlign: TextAlign.center,
            style: text.headlineMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Order ${order.id} · ${order.dateLabel}',
            textAlign: TextAlign.center,
            style: text.bodySmall,
          ),
          const SizedBox(height: 24),

          for (final line in secretLines)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutBack,
                builder: (context, value, child) => Opacity(
                  opacity: value.clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: 0.9 + 0.1 * value,
                    child: child,
                  ),
                ),
                child: Card(
                  margin: EdgeInsets.zero,
                  color: c.chip,
                  elevation: 0,
                  shape: AppTheme.cardShape,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.auto_awesome, size: 18, color: c.accent),
                            const SizedBox(width: 8),
                            Text(
                              'Your secret book is...',
                              style: text.titleMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        OrderLineTile(line: line),
                      ],
                    ),
                  ),
                ),
              ),
            ),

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
                  Text('Your books', style: text.titleMedium),
                  const SizedBox(height: 8),
                  for (final line in order.lines) OrderLineTile(line: line),
                  Divider(color: c.border),
                  Row(
                    children: [
                      Expanded(child: Text('Total', style: text.titleMedium)),
                      Text(
                        order.totalLabel,
                        style: text.titleMedium?.copyWith(color: c.primary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => goToTab(context, 0),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
            ),
            child: const Text('Continue browsing'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const PurchasesScreen()),
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
            ),
            child: const Text('View my purchases'),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(),
    );
  }
}