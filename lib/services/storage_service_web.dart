// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

/// Saves string to web browser localStorage.
void saveStringToStorage(String key, String value) {
  try {
    html.window.localStorage[key] = value;
  } catch (_) {}
}

/// Loads string from web browser localStorage.
String? loadStringFromStorage(String key) {
  try {
    return html.window.localStorage[key];
  } catch (_) {
    return null;
  }
}
