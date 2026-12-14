import '../services/storage_service.dart';
import 'book_list_provider.dart';

class FavoritesProvider extends BookListProvider {
  FavoritesProvider(StorageService storage) : super(storage, 'favorites');
}