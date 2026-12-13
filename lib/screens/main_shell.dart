import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/nav_provider.dart';
import '../widgets/app_bottom_nav.dart';
import 'home_screen.dart';
import 'placeholder_screen.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final index = context.watch<NavProvider>().index;

    return Scaffold(
      body: IndexedStack(
        index: index,
        children: const [
          HomeScreen(),
          PlaceholderScreen(
            title: 'Pending',
            icon: Icons.bookmark_border,
            message: 'Books you save for later will appear here.',
          ),
          PlaceholderScreen(
            title: 'Favorites',
            icon: Icons.favorite_border,
            message: 'Your favorite books will appear here.',
          ),
          PlaceholderScreen(
            title: 'Clubs',
            icon: Icons.groups_outlined,
            message: 'Book clubs are coming soon.',
          ),
          PlaceholderScreen(
            title: 'Cart',
            icon: Icons.shopping_cart_outlined,
            message: 'Your cart is empty.',
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(),
    );
  }
}