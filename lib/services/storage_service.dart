import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Platform-safe, persistent storage service for caching placed orders.
/// Works seamlessly across Android, iOS, and Web.
class StorageService {
  static const String _key = 'ecommerce_placed_orders_v1';

  /// Saves raw JSON string to persistent storage (SharedPreferences / LocalStorage).
  static Future<void> saveOrders(String jsonString) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonString);
    } catch (e) {
      debugPrint('Failed to save orders to persistent storage: $e');
    }
  }

  /// Loads raw JSON string from persistent storage, or returns null.
  static Future<String?> loadOrders() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_key);
    } catch (e) {
      debugPrint('Failed to load orders from persistent storage: $e');
      return null;
    }
  }
}
