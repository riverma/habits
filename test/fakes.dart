import 'package:habits/src/storage/key_value.dart';

class MemoryStore implements KeyValueStore {
  MemoryStore([Map<String, String>? seed]) : map = {...?seed};
  final Map<String, String> map;
  @override
  Future<String?> read(String key) async => map[key];
  @override
  Future<void> write(String key, String value) async => map[key] = value;
}
