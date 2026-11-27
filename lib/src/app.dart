import 'package:flutter/material.dart'
    show MaterialApp, ThemeData, ThemeMode, ColorScheme, Brightness, NoSplash;
import 'package:flutter/widgets.dart';

import 'core/store.dart';
import 'ink/theme.dart';
import 'ink/tokens.dart';
import 'screens/checklist.dart';
import 'screens/habits_edit.dart';
import 'screens/page.dart';
import 'screens/stats.dart';
import 'strings.dart';

class HabitsApp extends StatefulWidget {
  const HabitsApp({super.key, required this.store});
  final HabitStore store;

  @override
  State<HabitsApp> createState() => _HabitsAppState();
}

class _HabitsAppState extends State<HabitsApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Left open past midnight? Jump to the new today when the app returns.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) widget.store.syncToToday();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final store = widget.store;
        final system = MediaQuery.platformBrightnessOf(context);
        final night = switch (store.themeChoice) {
          ThemeChoice.paper => false,
          ThemeChoice.night => true,
          ThemeChoice.system => system == Brightness.dark,
        };
        final p = InkPalette.of(night: night, full: store.fullRange);
        final scheme = ColorScheme(
          brightness: night ? Brightness.dark : Brightness.light,
          primary: p.body,
          onPrimary: p.onSelected,
          secondary: p.body,
          onSecondary: p.onSelected,
          error: p.body,
          onError: p.onSelected,
          surface: p.canvas,
          onSurface: p.body,
        );
        return MaterialApp(
          title: S.appName,
          debugShowCheckedModeBanner: false,
          themeMode: night ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData(
            colorScheme: scheme,
            useMaterial3: true,
            splashFactory: NoSplash.splashFactory,
            scaffoldBackgroundColor: p.canvas,
          ),
          builder: (context, child) => Ink(
            palette: p,
            child: ColoredBox(
              color: p.canvas,
              child: DefaultTextStyle(style: InkType(p).ui, child: child!),
            ),
          ),
          // Keeps the old web app's #edit (now the Edit habits page) and #stats links working. Any other
          // hash (such as #install) just opens the checklist.
          onGenerateInitialRoutes: (name) => [
            inkRoute((_) => ChecklistScreen(store: store)),
            if (name.contains('edit'))
              inkRoute((_) => HabitsEditScreen(store: store)),
            if (name.contains('stats'))
              inkRoute((_) => StatsScreen(store: store)),
          ],
          onGenerateRoute: (_) =>
              inkRoute((_) => ChecklistScreen(store: store)),
        );
      },
    );
  }
}
