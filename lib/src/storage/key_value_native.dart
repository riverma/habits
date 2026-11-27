import 'package:shared_preferences/shared_preferences.dart';

import 'key_value.dart';

class _PrefsStore implements KeyValueStore {
  _PrefsStore(this._p);
  final SharedPreferences _p;
  @override
  Future<String?> read(String key) async => _p.getString(key);
  @override
  Future<void> write(String key, String value) => _p.setString(key, value);
}

Future<KeyValueStore> openStore() async =>
    _PrefsStore(await SharedPreferences.getInstance());
