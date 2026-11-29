import 'dart:io';

const String _androidPkg = 'com.example.flutter_ecommerce';

List<String> _candidatePaths(String key) {
  final paths = <String>[];
  final androidDirs = [
    '/data/user/0/$_androidPkg/files',
    '/data/data/$_androidPkg/files',
    '/data/user/0/$_androidPkg/app_flutter',
    '/data/data/$_androidPkg/app_flutter',
  ];
  for (final dirPath in androidDirs) {
    try {
      if (Directory(dirPath).parent.existsSync()) {
        paths.add('$dirPath/$key.json');
      }
    } catch (_) {}
  }
  try {
    final tempParent = Directory.systemTemp.parent;
    paths.add('${tempParent.path}/files/$key.json');
  } catch (_) {}
  paths.add('${Directory.systemTemp.path}/$key.json');
  return paths;
}

/// Saves raw string directly to private app storage on disk.
void saveStringToStorage(String key, String value) {
  for (final filePath in _candidatePaths(key)) {
    try {
      final file = File(filePath);
      if (!file.parent.existsSync()) {
        file.parent.createSync(recursive: true);
      }
      file.writeAsStringSync(value, flush: true);
      return;
    } catch (_) {
      // Try next candidate path if this directory is not writable.
    }
  }
}

/// Loads raw string from private app storage on disk.
String? loadStringFromStorage(String key) {
  for (final filePath in _candidatePaths(key)) {
    try {
      final file = File(filePath);
      if (file.existsSync()) {
        return file.readAsStringSync();
      }
    } catch (_) {
      // Try next candidate path.
    }
  }
  return null;
}
