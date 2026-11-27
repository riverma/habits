import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:habits/src/core/dates.dart';
import 'package:habits/src/core/models.dart';
import 'package:habits/src/core/stats.dart';
import 'package:habits/src/core/store.dart';
import 'package:habits/src/storage/key_value.dart';

import 'fakes.dart';

void main() {
  final text = File('test/fixtures/backup_v1.json').readAsStringSync();
  final expected = jsonDecode(
    File('test/fixtures/expected_stats.json').readAsStringSync(),
  ) as Map<String, dynamic>;

  group('backup compatibility (web app v1 format)', () {
    test('imports a web-app backup', () {
      final d = HabitData.tryParseString(text)!;
      expect(d.habits.length, 4);
      expect(d.days.length, 99);
      expect(d.habits[2].name, 'Stretch “café” ✓');
    });

    test('export is byte-identical to the web app export', () {
      // The fixture was written with JSON.stringify(state, null, 2).
      expect(HabitData.tryParseString(text)!.encode(), text);
    });

    test('keeps unknown fields and orphan counts through a round trip', () {
      final raw = jsonDecode(text) as Map<String, dynamic>;
      (raw['habits'] as List).first['color'] = 'x';
      final d = HabitData.tryParse(raw)!;
      final back = jsonDecode(d.encode()) as Map<String, dynamic>;
      expect((back['habits'] as List).first['color'], 'x');
      final someDay = (back['days'] as Map).values.first as Map;
      expect((someDay['counts'] as Map).containsKey('h_deleted9'), isTrue);
    });

    test('rejects what the web app rejects', () {
      expect(HabitData.tryParseString('not json'), isNull);
      expect(
        HabitData.tryParse({'version': 2, 'habits': [], 'days': {}}),
        isNull,
      );
      expect(HabitData.tryParse({'version': 1, 'days': {}}), isNull);
      expect(
        HabitData.tryParse({'version': 1, 'habits': [], 'days': []}),
        isNull,
      );
      expect(HabitData.tryParse([]), isNull);
      expect(
        HabitData.tryParse({'version': 1, 'habits': [], 'days': {}}),
        isNotNull,
      );
    });

    test('tolerates sloppy entries instead of crashing', () {
      final d = HabitData.tryParse({
        'version': 1,
        'habits': [
          {'id': 'a', 'minimum': 0}, // minimum clamps to 1
          {'name': 'no id'}, // dropped
          'junk',
        ],
        'days': {
          '2026-01-01': {
            'counts': {'a': 2.0},
          },
          '2026-01-02': {},
        },
      })!;
      expect(d.habits.single.minimum, 1);
      expect(d.days['2026-01-01']!['a'], 2);
      expect(d.days['2026-01-02'], isEmpty);
    });
  });

  group('statistics match the web app', () {
    final d = HabitData.tryParseString(text)!;
    test('overall', () {
      final o = overallStats(d);
      final e = expected['overall'] as Map;
      expect(o.totalActiveDays, e['totalActiveDays']);
      expect(o.firstKey, e['firstKey']);
      expect(o.lastKey, e['lastKey']);
      expect(o.passRate, e['overallPassRate']);
    });
    for (final h in HabitData.tryParseString(text)!.habits) {
      test('habit ${h.id}', () {
        final s = statsForHabit(d, h);
        final e = (expected['habits'] as Map)[h.id] as Map;
        expect(s.totalActiveDays, e['totalActiveDays']);
        expect(s.passedDays, e['passedDays']);
        expect(s.passRate, e['passRate']);
        expect(s.totalReps, e['totalReps']);
        expect(s.avgPerDay, e['avgPerDay']);
        expect(s.currentStreak, e['currentStreak']);
        expect(s.longestStreak, e['longestStreak']);
      });
    }
  });

  group('dates', () {
    test('format lines', () {
      expect(formatDateLine('2026-11-22'), 'November 22nd');
      expect(formatDateLine('2026-11-11'), 'November 11th');
      expect(formatDateLine('2026-03-03'), 'March 3rd');
      expect(formatSubDateLine('2026-11-26'), 'Thursday, 2026');
      expect(formatSubDateLine('2026-11-22'), 'Sunday, 2026');
    });
    test('addDays crosses month and year', () {
      expect(addDays('2026-12-31', 1), '2027-01-01');
      expect(addDays('2026-03-01', -1), '2026-02-28');
    });
  });

  group('store', () {
    late MemoryStore kv;
    late HabitStore store;
    var today = '2026-11-26';
    setUp(() async {
      today = '2026-11-26';
      kv = MemoryStore();
      store = HabitStore(kv, today: () => today);
      await store.load();
    });

    test('add habit seeds today only when today is active', () {
      final a = store.addHabit(name: 'A');
      expect(store.data.days, isEmpty);
      store.increment(a.id);
      final b = store.addHabit(name: 'B');
      expect(store.data.days[today]![b.id], 0);
      expect(store.data.habits.last.createdAt, today);
    });

    test('decrement floors at zero and keeps the day active', () {
      final a = store.addHabit();
      store.increment(a.id);
      store.decrement(a.id);
      store.decrement(a.id);
      expect(store.count(today, a.id), 0);
      expect(store.data.days.containsKey(today), isTrue);
    });

    test('delete keeps history as orphans; reorder works', () {
      final a = store.addHabit(name: 'A'), b = store.addHabit(name: 'B');
      store.increment(a.id);
      store.moveHabit(a.id, 1);
      expect(store.data.habits.map((h) => h.name), ['B', 'A']);
      store.moveHabit(a.id, 1); // already last: no-op
      store.deleteHabit(a.id);
      expect(store.data.habits.single.id, b.id);
      expect(store.data.days[today]!.containsKey(a.id), isTrue);
    });

    test('minimum never drops below 1', () {
      final a = store.addHabit(minimum: 0);
      expect(a.minimum, 1);
      store.updateHabit(a.id, minimum: -4);
      expect(a.minimum, 1);
    });

    test('hint retires after the first logged count', () {
      final a = store.addHabit();
      expect(store.hasEverLogged, isFalse);
      store.increment(a.id);
      expect(store.hasEverLogged, isTrue);
    });

    test('day navigation stops at today; midnight rollover', () {
      store.previousDay();
      expect(store.viewedDate, '2026-11-25');
      store.nextDay();
      store.nextDay();
      expect(store.viewedDate, today);
      store.previousDay();
      today = '2026-11-27';
      store.syncToToday();
      expect(store.viewedDate, '2026-11-27');
    });

    test('persists under the web app key and reloads', () async {
      final a = store.addHabit(name: 'Run', minimum: 2);
      store.increment(a.id);
      await store.flush();
      expect(kv.map.containsKey(habitsStorageKey), isTrue);
      final again = HabitStore(kv, today: () => today);
      await again.load();
      expect(again.data.habits.single.name, 'Run');
      expect(again.count(today, a.id), 1);
    });

    test(
      'loads data written by the web app; corrupt blob starts fresh',
      () async {
        final web = HabitStore(MemoryStore({habitsStorageKey: text}));
        await web.load();
        expect(web.data.habits.length, 4);
        final bad = HabitStore(MemoryStore({habitsStorageKey: '{oops'}));
        await bad.load();
        expect(bad.data.habits, isEmpty);
      },
    );

    test('appearance persists', () async {
      store.setThemeChoice(ThemeChoice.night);
      store.setFullRange(true);
      await store.flush();
      final again = HabitStore(kv);
      await again.load();
      expect(again.themeChoice, ThemeChoice.night);
      expect(again.fullRange, isTrue);
    });
  });
}
