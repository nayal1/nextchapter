import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/nav_provider.dart';
import '../widgets/app_bottom_nav.dart';
import 'cart_screen.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'pending_screen.dart';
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
          PendingScreen(),
          FavoritesScreen(),
          PlaceholderScreen(
            title: 'Clubs',
            icon: Icons.groups_outlined,
            message: 'Book clubs are coming soon.',
          ),
          CartScreen(),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(),
    );
  }
}