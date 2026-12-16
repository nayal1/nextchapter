import 'package:flutter/material.dart';

IconData genreIcon(String genre) => switch (genre) {
      'Mystery' => Icons.search,
      'Fantasy' => Icons.auto_fix_high,
      'Sci-Fi' => Icons.rocket_launch_outlined,
      'Romance' => Icons.favorite_border,
      'Fiction' => Icons.menu_book_outlined,
      'Self-Help' => Icons.self_improvement,
      'Business' => Icons.trending_up,
      'History' => Icons.account_balance_outlined,
      _ => Icons.groups_outlined,
    };