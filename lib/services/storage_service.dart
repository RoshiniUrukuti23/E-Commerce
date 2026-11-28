// Conditional import to support web localStorage without breaking Android APK compilation
import 'storage_service_stub.dart'
    if (dart.library.html) 'storage_service_web.dart' as platform_storage;

/// Platform-safe storage service for caching placed orders.
class StorageService {
  static const String _key = 'ecommerce_placed_orders_v1';

  /// Saves raw JSON string to storage if on web, or no-op on non-web.
  static void saveOrders(String jsonString) {
    platform_storage.saveStringToStorage(_key, jsonString);
  }

  /// Loads raw JSON string from storage if on web, or returns null.
  static String? loadOrders() {
    return platform_storage.loadStringFromStorage(_key);
  }
}
