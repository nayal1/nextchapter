# NextChapter

An online book store for Flutter with a calm, warm, library-like design. Browse a live catalog, save books for later, get recommendations from your favorites, buy a **secret book** whose title is revealed only after purchase, and join reader clubs.

Final project for Mobile Development (RMPFlutter 3301), Narxoz University.

## Screenshots

<table>
  <tr>
    <td align="center"><img src="screenshots/01-home.png" width="220" alt="Home"><br><b>Home</b><br>Genres, recommendations, secret book</td>
    <td align="center"><img src="screenshots/02-book-detail.png" width="220" alt="Book detail"><br><b>Book detail</b><br>Cover gallery, rating, description</td>
    <td align="center"><img src="screenshots/03-secret-book.png" width="220" alt="Secret book"><br><b>Secret book</b><br>Genre, age rating and price only</td>
  </tr>
  <tr>
    <td align="center"><img src="screenshots/04-cart.png" width="220" alt="Cart"><br><b>Cart</b><br>Quantity, selection, subtotal</td>
    <td align="center"><img src="screenshots/05-payment.png" width="220" alt="Payment"><br><b>Payment</b><br>Validated demo form</td>
    <td align="center"><img src="screenshots/06-clubs.png" width="220" alt="Club"><br><b>Clubs</b><br>Posts, likes, comments</td>
  </tr>
  <tr>
    <td align="center"><img src="screenshots/07-favorites.png" width="220" alt="Favorites"><br><b>Favorites</b><br>Move to Pending, add to cart</td>
    <td align="center"><img src="screenshots/08-dark-mode.png" width="220" alt="Dark mode account"><br><b>Account, dark theme</b><br>Profile, settings, purchases</td>
    <td></td>
  </tr>
</table>

## Features

- **Live catalog.** Books, covers, ratings and descriptions come from the [Open Library API](https://openlibrary.org/developers/api). Home has genre chips, search, "Top Selling" and Pull-to-Refresh.
- **Favorites and Pending.** Favorites are books you like. Pending is a separate "save for later" list. A book can move between them or into the cart.
- **Recommendations.** Content-based: the genres and authors of your favorites are used to search for similar books. There is no LLM, and the Account page has a toggle to turn personalization off.
- **Secret books.** The buyer sees only the genre, age rating and price. The real book is picked after purchase from that genre and never repeats a book already owned.
- **Cart.** Select items, change quantity (1 to 10), remove with Undo, buy one item or all selected.
- **Payment.** Validated demo form (16-digit card, MM/YY not expired, 3-digit CVV). Nothing is charged and card details are never stored.
- **Clubs.** Join interest clubs, write posts, like and comment. Stored locally.
- **Account.** Edit profile, change password, order history, dark mode toggle.
- **Theme.** Light and dark palettes, switchable from the moon/sun icon on every screen. The choice survives a restart.
- **Guest mode.** Browsing is open. Cart, favorites, pending, buying, reviews, clubs and the Account page require login.

### Demo login

| Field | Value |
| --- | --- |
| Email | `naya@narxoz.kz` |
| Password | `1234` |

Login is a local stub for the course. The session email and password are stored in the iOS Keychain through `flutter_secure_storage`.

## Architecture

State management is **Provider** (`ChangeNotifier`). The code is split into layers:

```
lib/
  main.dart          startup and MultiProvider
  data/              seed data (secret book variants, seed clubs and posts)
  models/            Book, CartItem, Order, Review, Club, ClubPost, SecretPick, WorkDetails
  providers/         auth, books, cart, favorites, pending, orders, reviews, clubs,
                     search, recommendations, secret_book, settings, theme, nav
  screens/           home, book_detail, preview, cart, payment, success, favorites,
                     pending, clubs, club, search, account, login, edit_profile,
                     change_password, purchases
  services/          api_service.dart (HTTP), storage_service.dart (disk)
  theme/             app_theme.dart (light and dark palettes)
  utils/             helpers: auth guard, snackbars, input formatters, image proxy
  widgets/           reusable UI: book card, cover, gallery, bottom nav, error view
test/                book_test.dart
```

### State and multi-screen sync

All screens read the same providers, so a change shows up everywhere at once. For example, the badges on the bottom navigation bar (Pending, Favorites, Cart) update on every screen when a book is added anywhere.

- `context.watch` is used inside `build` to subscribe and rebuild (for example `FavoriteButton`, `AppBottomNav`).
- `context.read` is used inside event handlers such as `onTap` and `onPressed`, where only a method call is needed and a subscription would be wrong.
- `ChangeNotifierProxyProvider` connects dependent providers: `RecommendationsProvider` follows `FavoritesProvider`, and `SecretBookProvider` follows `OrdersProvider`.
- Lists are exposed as unmodifiable, so the UI can change state only through provider methods that call `notifyListeners()`.

## Networking

`ApiService` wraps the `http` package:

- 15 second timeout, with readable messages for timeout and no connection.
- Automatic retry (2 times, with 1 s and 2 s delays) on HTTP 429, 502, 503 and 504.
- If a sorted search fails, it retries once without sorting.
- Models are type-safe. `Book.fromJson` uses `(json['price'] as num).toDouble()`, so an `int` from the server cannot crash the app. `Book.fromSearchJson` is tolerant of fields that can be a `String` or a `List`.

Every request has three UI states, driven by an enum and a `switch`: **Loading** (spinner), **Success** (data) and **Error** (message with a **Retry** button). Each Home section loads independently, so one failing section does not break the page. Pull-to-Refresh keeps the old data if the refresh fails.

Open Library does not sell books, so prices (9.99 to 24.99) are derived deterministically from the book id, and the age rating is derived from the genre.

Cover images come from archive.org, which can time out on some networks, so they go through the free image proxy `wsrv.nl` with retries and a direct-load fallback. They are cached on disk by `cached_network_image`.

## Local storage

| What | Where | Format |
| --- | --- | --- |
| Theme (light or dark) | `shared_preferences`, read **before** `runApp()` | bool |
| Cart, favorites, pending | `shared_preferences` | JSON via `jsonEncode` |
| Orders, reviews, settings, profile | `shared_preferences` | JSON |
| Club posts and joined clubs | `shared_preferences` | JSON |
| Session email and password | iOS Keychain (`flutter_secure_storage`) | string |
| Book covers | disk cache (`cached_network_image`) | image |

`main()` awaits storage and auth before `runApp()`, and the providers load their data in their constructors inside `try/catch`, so damaged data cannot crash a cold start. After force-quitting the app, the theme, login, cart, favorites, orders and club posts come back unchanged.

## Limitations

- The catalog itself is not cached offline. Without internet, Home shows the Error state with Retry.
- Login and payment are demo stubs with no backend.
- Clubs, posts and comments are stored on the device and are not shared between devices.
- Genre labels come from Open Library search results, so a book can carry a genre that does not match its real one.

## Run

Requirements: Flutter (Dart 3), Xcode with an iOS simulator, CocoaPods.

```bash
flutter pub get
cd ios && pod install && cd ..
flutter run
```

Tests:

```bash
flutter test
```

## Packages

`provider`, `http`, `shared_preferences`, `flutter_secure_storage`, `cached_network_image`, `google_fonts` (Lora for headings, Inter for body text).