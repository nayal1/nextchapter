import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class BookCover extends StatelessWidget {
  const BookCover({super.key, required this.url, this.radius = 12});

  final String? url;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final placeholder = Container(
      color: c.chip,
      alignment: Alignment.center,
      child: Icon(Icons.menu_book_rounded, color: c.accent),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: url == null
          ? placeholder
          : Image.network(
              url!,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) =>
                  progress == null ? child : placeholder,
              errorBuilder: (context, error, stackTrace) => placeholder,
            ),
    );
  }
}