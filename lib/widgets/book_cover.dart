import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/image_proxy.dart';

class BookCover extends StatefulWidget {
  const BookCover({
    super.key,
    required this.url,
    this.previewUrl,
    this.radius = 12,
  });

  final String? url;
  final String? previewUrl;
  final double radius;

  @override
  State<BookCover> createState() => _BookCoverState();
}

class _BookCoverState extends State<BookCover> {
  static const _maxRetries = 3;

  int _attempt = 0;
  Timer? _retryTimer;

  @override
  void didUpdateWidget(BookCover oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _retryTimer?.cancel();
      _attempt = 0;
    }
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    super.dispose();
  }

  void _scheduleRetry() {
    if (_attempt >= _maxRetries) return;
    if (_retryTimer?.isActive ?? false) return;

    _retryTimer = Timer(Duration(seconds: 2 * (_attempt + 1)), () {
      if (mounted) setState(() => _attempt++);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final url = widget.url;

    final placeholder = ColoredBox(
      color: c.chip,
      child: Center(child: Icon(Icons.menu_book_rounded, color: c.accent)),
    );

    if (url == null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(widget.radius),
        child: placeholder,
      );
    }

    final shownUrl = _attempt.isEven ? proxiedImageUrl(url) : url;
    final preview = widget.previewUrl;

    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      child: CachedNetworkImage(
        key: ValueKey('$shownUrl-$_attempt'),
        imageUrl: shownUrl,
        cacheKey: url,
        fit: BoxFit.cover,
        fadeInDuration: const Duration(milliseconds: 250),
        placeholder: (context, _) {
          if (preview == null) return placeholder;
          return CachedNetworkImage(
            imageUrl: proxiedImageUrl(preview),
            cacheKey: preview,
            fit: BoxFit.cover,
            fadeInDuration: Duration.zero,
            placeholder: (context, _) => placeholder,
            errorWidget: (context, _, error) => placeholder,
          );
        },
        errorWidget: (context, _, error) {
          if (_attempt == 0) {
            debugPrint('COVER FAILED: $shownUrl -> $error');
          }
          _scheduleRetry();
          return placeholder;
        },
      ),
    );
  }
}