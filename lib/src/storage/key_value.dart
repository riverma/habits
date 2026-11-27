/// Tiny async key/value store. The web build writes straight to
/// `window.localStorage` under the web app's original key, so people who
/// used the earlier static version keep their data at the same address.
library;

import 'key_value_native.dart'
    if (dart.library.js_interop) 'key_value_web.dart';

abstract class KeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
}

Future<KeyValueStore> openKeyValueStore() => openStore();

/// Same key the original web app used.
const habitsStorageKey = 'riverma.habit-tracker.v1';

/// Appearance settings (new in the Flutter version).
const appearanceStorageKey = 'riverma.habits.appearance.v1';
