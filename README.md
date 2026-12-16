# NextChapter

NextChapter is an online bookstore for readers, built with Flutter as a final capstone project for the IOS Development course. The catalog is live: it is loaded from the public [Open Library](https://openlibrary.org/developers/api) REST API.

The design is calm and warm: beige and light-brown tones, a library feel, a bottom navigation bar on every screen.

## Features

- **Live catalog** from Open Library: recommended books, top selling by genre, popular sections, search, and a "You May Also Like" block on every book page.
- **Book page** with a cover gallery (swipe and page dots when a book has several covers), the full description from the API, details, a rating and user reviews. Covers fly in with a Hero transition.
- **Favorites, Pending ("buy later") and Cart.** Cart items have quantity buttons (+ / -), select-all, a subtotal and an Undo snackbar when something is removed.
- **Checkout flow:** Payment (validated form), Success screen, and a Previous Purchases history.
- **Secret Book:** the buyer sees only the genre, the age rating and the price. The real book is revealed after purchase. Pull-to-refresh on Home shows a different secret book (a different genre), and variants that were already bought never appear again.
- **Recommendations** based on favorites: a simple content-based algorithm (no LLM). Favorite genres are counted, popular books from the top genres are loaded, already liked books are removed, and the rest is ranked by genre matches. It can be switched off in Account.
- **Book clubs:** a list with a genre filter and sorting, a club page with posts, likes and comments. Everything is stored on the device.
- **Preview reader:** 5 pages of sample text, with "Add to Cart" and "Save for later" at the end.
- **Account:** Edit Profile, Change Password, Previous Purchases, Dark mode and Personalized recommendations toggles.
- **Light and dark themes**, applied before the first frame.

## Login and access rules

Login is a stub for the demo:

| Email | Password |
|---|---|
| `naya@narxoz.kz` | `1234` |

Browsing is open to guests. A guest is asked to sign in when they try to do something with a book (cart, favorites, pending, review), join a club, post, like or comment, or open the Account page. Wrong email, wrong password and empty or invalid fields all show their own error messages.

## Architecture

```
lib/
├── main.dart            # startup: loads storage and session, registers providers
├── data/                # static data (secret book variants, seed clubs and posts)
├── models/              # Book, CartItem, Order, Club, ClubPost, Review, ...
├── providers/           # ChangeNotifier classes (state and business logic)
├── screens/             # full screens
├── services/            # ApiService (HTTP) and StorageService (SharedPreferences)
├── theme/               # colors and ThemeData for light and dark themes
├── utils/               # small helpers (navigation, snackbars, auth guard, formatters)
└── widgets/             # reusable widgets (cards, bottom navigation, cover, ...)
```

Models know nothing about the UI, providers know nothing about widgets, and screens only read state and call provider methods.

### State management: Provider

State is shared between screens with [`provider`](https://pub.dev/packages/provider). All providers are registered once in `main.dart` with `MultiProvider`.

| Provider | Responsibility |
|---|---|
| `AuthProvider` | stub login, session, profile, password change |
| `ThemeProvider` | light or dark theme |
| `NavProvider` | selected tab of the bottom bar |
| `BooksProvider` | home sections, genre filter, book details |
| `SearchProvider` | search with idle, loading, results and error states |
| `CartProvider` | cart items, quantity, selection, subtotal |
| `FavoritesProvider`, `PendingProvider` | saved lists (share the `BookListProvider` base class) |
| `OrdersProvider` | checkout, purchase history, secret book reveal |
| `SecretBookProvider` | current secret book, skips bought ones |
| `RecommendationsProvider` | recommendations from favorites |
| `ReviewsProvider`, `ClubsProvider` | reviews, clubs, posts, likes, comments |
| `SettingsProvider` | personalized recommendations switch |

Two providers depend on others through `ChangeNotifierProxyProvider`: `RecommendationsProvider` is recalculated whenever favorites change, and `SecretBookProvider` is updated whenever orders change.

Rule used everywhere: `context.watch` is used inside `build()` so the widget rebuilds when data changes, and `context.read` is used inside event handlers (button taps) where no subscription is needed. For example, the bottom bar watches the cart, favorites and pending providers, so the badges update on every screen at once.

## Networking

The app uses two Open Library endpoints:

- `GET /search.json`: books for every home section, search and recommendations (only the needed `fields` are requested, with `sort=readinglog` or `want_to_read` for popularity);
- `GET /works/{id}.json`: full description and all cover ids of a book.

Details:

- **Type-safe parsing.** `Book.fromJson` casts every field explicitly, for example `(json['price'] as num).toDouble()`. The search response is tolerant: `first_sentence` may be a string or a list, descriptions may be a string or an object, and missing fields get defaults.
- **Three UI states** on every network screen: a spinner while loading, the content on success, and an error message with a **Retry** button.
- **Resilience.** Requests time out after 15 seconds. Temporary server errors (429, 502, 503, 504) are retried automatically. If a sorted query fails, it is repeated without sorting. A failed home section does not break the others, and a failed Pull-to-Refresh keeps the old data on screen.
- **Price and age rating.** Open Library has no prices or age ratings, so the price is derived deterministically from the book id (USD 9.99 to 24.99) and the age rating from the genre.

### Cover images

Cover images are served from `archive.org`, which is unreachable on some networks. As a workaround, covers are loaded through the free image proxy `wsrv.nl` first, then directly, with several automatic retries. A placeholder icon is shown until the real cover arrives. Covers are cached on disk, so they appear without internet after the first load.

## Local storage

| Where | What |
|---|---|
| `shared_preferences` (JSON via `jsonEncode`) | theme, cart, favorites, pending, reviews, orders, settings, profile, club posts and joined clubs |
| `flutter_secure_storage` (Keychain on iOS, Keystore on Android) | login session and password |
| disk cache (`cached_network_image`) | book covers |

The theme and the session are loaded **before** `runApp()`, so the app starts in the right theme and login state. Every loader is wrapped in `try/catch`, so corrupted data can never crash the app on a cold start. Card numbers are never stored, even locally.

To check persistence: add books to the cart, favorites and pending, place an order, write a review and a club post, switch the theme, then kill the app and start it again. Everything stays.

## Notes and limitations

- Login is a demo stub, there is no real backend.
- Payment is a demo: nothing is charged and card details are not stored.
- The preview text is original sample text shared by all books, not an excerpt from the book.
- Clubs, posts, comments, likes and reviews live only on the device; they are not shared between users.
- Favorites, cart and other lists are not per-user, since there is a single stub account.

## Running the project

Requirements: Flutter (stable channel) with the Dart SDK version from `pubspec.yaml`, Xcode for iOS, and CocoaPods (`flutter_secure_storage` has native iOS code).

```bash
flutter pub get
cd ios && pod install && cd ..
flutter run
```

Run the unit tests and the static analysis:

```bash
flutter test
flutter analyze
```

## Packages

`provider`, `http`, `shared_preferences`, `flutter_secure_storage`, `cached_network_image`, `google_fonts`.