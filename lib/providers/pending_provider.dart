import '../services/storage_service.dart';
import 'book_list_provider.dart';

class PendingProvider extends BookListProvider {
  PendingProvider(StorageService storage) : super(storage, 'pending');
}