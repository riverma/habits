import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habits/src/strings.dart';
import 'package:habits/src/app.dart';
import 'package:habits/src/core/models.dart';
import 'package:habits/src/core/store.dart';
import 'package:habits/src/storage/key_value.dart';

import 'fakes.dart';

Future<HabitStore> pumpApp(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double textScale = 1,
  Map<String, String>? seed,
  String today = '2026-11-26',
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearAllTestValues();
  });
  final store = HabitStore(MemoryStore(seed), today: () => today);
  await store.load();
  await tester.pumpWidget(HabitsApp(store: store));
  await tester.pump();
  return store;
}

/// Opens one habit's editor via the header's Edit habits page.
Future<void> openHabitEditor(WidgetTester tester, String name) async {
  await tester.tap(find.bySemanticsLabel('Edit habits'));
  await tester.pump();
  await tester.tap(find.bySemanticsLabel('Edit $name'));
  await tester.pump();
}

String fixture() => File('test/fixtures/backup_v1.json').readAsStringSync();

final pageScroll = find.descendant(
  of: find.byType(SingleChildScrollView).last,
  matching: find.byType(Scrollable),
).first;

void main() {
  testWidgets('empty state, add a habit from the checklist, edit it', (
    tester,
  ) async {
    final store = await pumpApp(tester);
    expect(find.text('No habits yet.'), findsOneWidget);
    expect(find.text('Tap Add habit below to start.'), findsOneWidget);

    await tester.tap(find.text('Add habit'));
    await tester.pump();
    // The habit exists at once and its editor is open.
    expect(store.data.habits.length, 1);
    expect(find.text('Edit habit'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).first, 'Walk');
    expect(store.data.habits.single.name, 'Walk');

    await tester.ensureVisible(find.bySemanticsLabel('Increase goal'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Increase goal'));
    await tester.pump();
    expect(store.data.habits.single.minimum, 2);

    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pump();
    expect(find.text('Walk'), findsOneWidget);
    expect(find.text('0 / 2'), findsOneWidget);
    expect(find.text('Add habit'), findsOneWidget);

    // The header's edit page lists it and reopens the editor.
    await openHabitEditor(tester, 'Walk');
    expect(find.text('Edit habit'), findsOneWidget);
  });

  testWidgets('tap adds, long-press subtracts, goal reached shows', (
    tester,
  ) async {
    final store = await pumpApp(tester);
    final h = store.addHabit(name: 'Water', minimum: 2);
    await tester.pump();
    final cell = find.textContaining('0 / 2');
    expect(find.text('Tap to add · long-press to subtract'), findsOneWidget);

    await tester.tap(cell);
    await tester.pump();
    await tester.tap(find.text('1 / 2'));
    await tester.pump();
    expect(store.count(store.viewedDate, h.id), 2);
    expect(find.text('2 / 2'), findsOneWidget);
    // The hint retires once something is logged.
    expect(find.text('Tap to add · long-press to subtract'), findsNothing);

    await tester.longPress(find.text('2 / 2'));
    await tester.pump();
    expect(store.count(store.viewedDate, h.id), 1);
  });

  testWidgets('day navigation: next is disabled on today', (tester) async {
    final store = await pumpApp(tester);
    store.addHabit(name: 'X');
    await tester.pump();
    expect(find.text('November 26th'), findsOneWidget);
    expect(find.text('Back to today'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Previous day'));
    await tester.pump();
    expect(find.text('November 25th'), findsOneWidget);
    expect(find.text('Back to today'), findsOneWidget);
    await tester.tap(find.text('Back to today'));
    await tester.pump();
    expect(find.text('November 26th'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Next day'));
    await tester.pump();
    expect(find.text('November 26th'), findsOneWidget);
  });

  testWidgets('delete asks first; history stays', (tester) async {
    final store = await pumpApp(tester);
    final h = store.addHabit(name: 'Gone');
    store.increment(h.id);
    await tester.pump();
    await openHabitEditor(tester, 'Gone');
    await tester.ensureVisible(find.text('Delete').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').first);
    await tester.pump();
    expect(find.textContaining('Past history will remain'), findsOneWidget);
    await tester.tap(find.text('Keep'));
    await tester.pump();
    expect(store.data.habits.length, 1);
    await tester.tap(find.text('Delete').first);
    await tester.pump();
    await tester.ensureVisible(find.text('Delete').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(store.data.habits, isEmpty);
    expect(store.data.days[store.viewedDate]!.containsKey(h.id), isTrue);
    // Back on the checklist.
    expect(find.text('No habits yet.'), findsOneWidget);
  });

  testWidgets('stats screen renders for a real backup', (tester) async {
    await pumpApp(
      tester,
      seed: {habitsStorageKey: fixture()},
      today: '2026-05-01',
    );
    await tester.tap(find.bySemanticsLabel('Statistics'));
    await tester.pump();
    expect(
      find.text('55%'),
      findsOneWidget,
    ); // overall, from the web app's code
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.text('last 10 weeks'), findsWidgets);
  });

  group('layout never overflows', () {
    final sizes = {
      'small phone': const Size(320, 568),
      'phone': const Size(390, 844),
      'iPad': const Size(1024, 1366),
    };
    for (final e in sizes.entries) {
      for (final scale in [1.0, 2.0, 3.0]) {
        testWidgets('${e.key} at ${scale}x text', (tester) async {
          await pumpApp(
            tester,
            size: e.value,
            textScale: scale,
            seed: {habitsStorageKey: fixture()},
            today: '2026-05-01',
          );
          for (final label in [null, 'Statistics', 'Edit habits', 'Settings']) {
            if (label != null) {
              if (label == 'Edit habits' || label == 'Settings') {
                await tester.tap(find.bySemanticsLabel('Back'));
                await tester.pump();
              }
              await tester.tap(find.bySemanticsLabel(label));
              await tester.pump();
            }
            expect(
              tester.takeException(),
              isNull,
              reason: 'on ${label ?? 'checklist'}',
            );
          }
        });
      }
    }
  });

  testWidgets('Night and full range apply', (tester) async {
    final store = await pumpApp(tester);
    store.setThemeChoice(ThemeChoice.night);
    store.setFullRange(true);
    await tester.pump();
    final box = tester.widget<ColoredBox>(find.byType(ColoredBox).first);
    expect(box.color, const Color(0xFF000000));
    expect(tester.takeException(), isNull);
  });

  testWidgets('history grid under a habit shows the caption and legend', (
    tester,
  ) async {
    final store = await pumpApp(tester);
    store.addHabit(name: 'Read');
    store.setShowGrid(true);
    await tester.pump();
    expect(find.text('last 10 weeks'), findsOneWidget);
    for (final k in ['goal met', 'goal missed', 'no entry']) {
      expect(find.text(k), findsOneWidget);
    }
  });

  testWidgets('goal-reached count cell has an accessible description', (
    tester,
  ) async {
    final store = await pumpApp(tester);
    final h = store.addHabit(name: 'Read');
    store.increment(h.id);
    await tester.pump();
    expect(
      find.bySemanticsLabel(RegExp(r'Read: 1 of 1\. Goal reached')),
      findsOneWidget,
    );
    final _ = HabitData(); // model is importable from tests
  });

  testWidgets('Settings has no habit editing or nav bar', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pump();
    for (final label in ['Appearance', 'About', 'Backup']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('Habit configuration'), findsNothing);
    expect(find.text('Add habit'), findsNothing);
    // Order: Appearance, Backup, then About at the bottom.
    double y(String t) => tester.getTopLeft(find.text(t)).dy;
    expect(y('Appearance'), lessThan(y('Backup')));
    expect(y('Backup'), lessThan(y('About')));
  });

  testWidgets('Save closes the habit editor', (tester) async {
    final store = await pumpApp(tester);
    final h = store.addHabit(name: 'Read');
    await tester.pump();
    await openHabitEditor(tester, 'Read');
    expect(find.text('Up'), findsNothing); // moving lives on the edit page
    await tester.ensureVisible(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Edit habit'), findsNothing);
    expect(find.text('Edit habits'), findsWidgets); // back on the list page
    expect(store.data.habits.single.id, h.id);
  });

  testWidgets('no pencil on checklist rows; header opens the edit page', (
    tester,
  ) async {
    final store = await pumpApp(tester);
    store.addHabit(name: 'A');
    await tester.pump();
    expect(find.bySemanticsLabel('Edit A'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Edit habits'));
    await tester.pump();
    expect(find.bySemanticsLabel('Edit A'), findsOneWidget);
    expect(find.textContaining('Drag the handle'), findsOneWidget);
    expect(find.textContaining('Tick habits to do bulk operations'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);
  });

  testWidgets('edit page: drag to reorder', (tester) async {
    final store = await pumpApp(tester);
    store.addHabit(name: 'A');
    store.addHabit(name: 'B');
    store.addHabit(name: 'C');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Edit habits'));
    await tester.pump();
    final handle = find.byType(ReorderableDragStartListener).first;
    await tester.timedDrag(
      handle,
      const Offset(0, 130),
      const Duration(milliseconds: 400),
    );
    await tester.pumpAndSettle();
    expect(store.data.habits.map((h) => h.name).toList(), ['B', 'C', 'A']);
  });

  testWidgets('edit page: bulk remove asks first', (tester) async {
    final store = await pumpApp(tester);
    final a = store.addHabit(name: 'A');
    store.addHabit(name: 'B');
    store.addHabit(name: 'C');
    store.increment(a.id);
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Edit habits'));
    await tester.pump();
    // Nothing selected: Remove is disabled.
    await tester.tap(find.text('Remove'));
    await tester.pump();
    expect(find.textContaining('Past history'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Select: A'));
    await tester.tap(find.bySemanticsLabel('Select: C'));
    await tester.pump();
    expect(find.text('2 selected'), findsOneWidget);
    await tester.tap(find.text('Remove'));
    await tester.pump();
    expect(find.textContaining('Remove 2 habits?'), findsOneWidget);
    expect(store.data.habits.length, 3);
    await tester.tap(find.text('Remove').first); // the confirmation's button
    await tester.pump();
    expect(store.data.habits.map((h) => h.name).toList(), ['B']);
    expect(store.data.days[store.viewedDate]!.containsKey(a.id), isTrue);
  });

  testWidgets('Japanese mode translates and persists', (tester) async {
    final store = await pumpApp(tester);
    store.addHabit(name: 'Walk');
    store.setLanguage(Lang.ja);
    await tester.pump();
    expect(find.text('日々'), findsOneWidget);
    expect(find.text('回数'), findsOneWidget);
    expect(find.textContaining('No data collected'), findsNothing);
    await store.flush();
    store.setLanguage(Lang.en);
    await tester.pump();
    expect(find.text('Hibi'), findsOneWidget);
  });
}
