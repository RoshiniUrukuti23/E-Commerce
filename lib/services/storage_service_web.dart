// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

/// Web implementation using window.localStorage.
void saveStringToStorage(String key, String value) {
  try {
    html.window.localStorage[key] = value;
  } catch (_) {}
}

String? loadStringFromStorage(String key) {
  try {
    return html.window.localStorage[key];
  } catch (_) {
    return null;
  }
}
