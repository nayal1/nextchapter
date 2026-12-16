import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/books_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/clubs_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/nav_provider.dart';
import 'providers/orders_provider.dart';
import 'providers/pending_provider.dart';
import 'providers/recommendations_provider.dart';
import 'providers/reviews_provider.dart';
import 'providers/search_provider.dart';
import 'providers/secret_book_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/main_shell.dart';
import 'services/api_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = await StorageService.create();
  final auth = await AuthProvider.create(storage);
  final api = ApiService();

  runApp(
    MultiProvider(
      providers: [
        Provider<StorageService>.value(value: storage),
        Provider<ApiService>.value(value: api),
        ChangeNotifierProvider<AuthProvider>.value(value: auth),
        ChangeNotifierProvider(create: (_) => ThemeProvider(storage)),
        ChangeNotifierProvider(create: (_) => NavProvider()),
        ChangeNotifierProvider(create: (_) => BooksProvider(api)..loadHome()),
        ChangeNotifierProvider(create: (_) => CartProvider(storage)),
        ChangeNotifierProvider(create: (_) => FavoritesProvider(storage)),
        ChangeNotifierProvider(create: (_) => PendingProvider(storage)),
        ChangeNotifierProvider(create: (_) => ReviewsProvider(storage)),
        ChangeNotifierProvider(create: (_) => SettingsProvider(storage)),
        ChangeNotifierProvider(create: (_) => OrdersProvider(storage, api)),
        ChangeNotifierProvider(create: (_) => ClubsProvider(storage)),
        ChangeNotifierProvider(create: (_) => SearchProvider(api)),
        ChangeNotifierProxyProvider<OrdersProvider, SecretBookProvider>(
          create: (_) => SecretBookProvider(),
          update: (_, orders, secretBook) {
            secretBook!.updatePurchased(orders.purchasedSecretIds);
            return secretBook;
          },
        ),
        ChangeNotifierProxyProvider<FavoritesProvider,
            RecommendationsProvider>(
          create: (_) => RecommendationsProvider(api),
          update: (_, favorites, recommendations) {
            recommendations!.update(favorites.books);
            return recommendations;
          },
        ),
      ],
      child: const NextChapterApp(),
    ),
  );
}

class NextChapterApp extends StatelessWidget {
  const NextChapterApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      title: 'NextChapter',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeProvider.mode,
      home: const MainShell(),
    );
  }
}