import 'package:web/web.dart' as web;

import 'key_value.dart';

class _LocalStorage implements KeyValueStore {
  @override
  Future<String?> read(String key) async {
    try {
      return web.window.localStorage.getItem(key);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(String key, String value) async {
    try {
      web.window.localStorage.setItem(key, value);
    } catch (_) {
      // Storage blocked or full: keep running, like the original app.
    }
  }
}

Future<KeyValueStore> openStore() async => _LocalStorage();
