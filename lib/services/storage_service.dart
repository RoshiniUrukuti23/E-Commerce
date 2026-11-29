import 'storage_service_stub.dart'
    if (dart.library.html) 'storage_service_web.dart' as platform_storage;

/// Platform-safe, persistent storage service for caching placed orders.
/// On Android/iOS/Desktop, uses private app internal file storage on disk.
/// On Web, uses browser localStorage.
class StorageService {
  static const String _key = 'ecommerce_placed_orders_v1';

  /// Saves raw JSON string to persistent storage.
  static void saveOrders(String jsonString) {
    platform_storage.saveStringToStorage(_key, jsonString);
  }

  /// Loads raw JSON string from persistent storage, or returns null.
  static String? loadOrders() {
    return platform_storage.loadStringFromStorage(_key);
  }
}
