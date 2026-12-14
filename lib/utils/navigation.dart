import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../providers/nav_provider.dart';
import '../screens/book_detail_screen.dart';

void openBook(BuildContext context, Book book, String heroTag) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => BookDetailScreen(book: book, heroTag: heroTag),
    ),
  );
}

void goToTab(BuildContext context, int index) {
  context.read<NavProvider>().setIndex(index);
  Navigator.of(context).popUntil((route) => route.isFirst);
}