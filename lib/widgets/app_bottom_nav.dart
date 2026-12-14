import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/nav_provider.dart';
import '../providers/pending_provider.dart';
import '../theme/app_theme.dart';
import '../utils/navigation.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key});

  Widget _icon(BuildContext context, IconData icon, int count) {
    final c = AppColors.of(context);

    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      backgroundColor: c.heart,
      textColor: Colors.white,
      child: Icon(icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    final currentIndex = context.watch<NavProvider>().index;
    final loggedIn = context.watch<AuthProvider>().isLoggedIn;
    final pending = context.watch<PendingProvider>().count;
    final favorites = context.watch<FavoritesProvider>().count;
    final cart = context.watch<CartProvider>().count;

    final pendingCount = loggedIn ? pending : 0;
    final favoritesCount = loggedIn ? favorites : 0;
    final cartCount = loggedIn ? cart : 0;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.border)),
      ),
      child: NavigationBar(
        height: 68,
        elevation: 0,
        selectedIndex: currentIndex,
        onDestinationSelected: (index) => goToTab(context, index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: _icon(context, Icons.bookmark_border, pendingCount),
            selectedIcon: _icon(context, Icons.bookmark, pendingCount),
            label: 'Pending',
          ),
          NavigationDestination(
            icon: _icon(context, Icons.favorite_border, favoritesCount),
            selectedIcon: _icon(context, Icons.favorite, favoritesCount),
            label: 'Favorites',
          ),
          const NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'Clubs',
          ),
          NavigationDestination(
            icon: _icon(context, Icons.shopping_cart_outlined, cartCount),
            selectedIcon: _icon(context, Icons.shopping_cart, cartCount),
            label: 'Cart',
          ),
        ],
      ),
    );
  }
}