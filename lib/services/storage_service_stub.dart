import 'dart:io';

File _getStorageFile(String key) {
  try {
    final parent = Directory.systemTemp.parent;
    final dir = Directory('${parent.path}/files');
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    return File('${dir.path}/$key.json');
  } catch (_) {
    return File('${Directory.systemTemp.path}/$key.json');
  }
}

/// Saves raw string directly to private app storage on disk.
void saveStringToStorage(String key, String value) {
  try {
    final file = _getStorageFile(key);
    file.writeAsStringSync(value, flush: true);
  } catch (_) {
    try {
      final fallback = File('${Directory.systemTemp.path}/$key.json');
      fallback.writeAsStringSync(value, flush: true);
    } catch (_) {}
  }
}

/// Loads raw string from private app storage on disk.
String? loadStringFromStorage(String key) {
  try {
    final file = _getStorageFile(key);
    if (file.existsSync()) {
      return file.readAsStringSync();
    }
    final fallback = File('${Directory.systemTemp.path}/$key.json');
    if (fallback.existsSync()) {
      return fallback.readAsStringSync();
    }
  } catch (_) {}
  return null;
}
