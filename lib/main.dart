import 'package:flutter/widgets.dart';

import 'src/app.dart';
import 'src/core/store.dart';
import 'src/storage/key_value.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = HabitStore(await openKeyValueStore());
  await store.load();
  runApp(HabitsApp(store: store));
}
