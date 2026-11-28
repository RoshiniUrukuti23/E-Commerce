/// Non-web fallback implementation (no dart:html).
void saveStringToStorage(String key, String value) {
  // Mobile platforms keep in-memory or can extend to SharedPreferences
}

String? loadStringFromStorage(String key) {
  return null;
}
