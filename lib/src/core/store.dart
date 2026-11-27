import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../storage/key_value.dart';
import '../strings.dart';
import 'dates.dart';
import 'models.dart';

enum ThemeChoice { system, paper, night }

/// App state: habits, history, which day is on screen, and appearance.
/// Behaviour mirrors the web app's script.js.
class HabitStore extends ChangeNotifier {
  HabitStore(this._kv, {String Function()? today, Random? random})
    : _today = today ?? (() => dateKey(DateTime.now())),
      _random = random ?? Random() {
    viewedDate = _today();
  }

  final KeyValueStore _kv;
  final String Function() _today;
  final Random _random;

  HabitData data = HabitData();
  late String viewedDate;

  ThemeChoice themeChoice = ThemeChoice.system;
  bool fullRange = false;
  bool showGrid = false;
  Lang language = Lang.en;

  /// Check-ins made this session, newest last, so Undo can step back.
  final List<(String date, String habitId)> _undo = [];
  bool get canUndo => _undo.isNotEmpty;

  Future<void> _writes = Future.value();

  String get today => _today();
  bool get viewingToday => viewedDate == today;

  /// Loads saved data. A corrupt blob starts fresh rather than crashing.
  Future<void> load() async {
    final raw = await _kv.read(habitsStorageKey);
    if (raw != null) data = HabitData.tryParseString(raw) ?? HabitData();
    // Default language follows the device unless a choice was saved.
    language = PlatformDispatcher.instance.locale.languageCode == 'ja'
        ? Lang.ja
        : Lang.en;
    final a = await _kv.read(appearanceStorageKey);
    if (a != null) {
      try {
        final m = jsonDecode(a);
        if (m is Map) {
          themeChoice = ThemeChoice.values.firstWhere(
            (t) => t.name == m['theme'],
            orElse: () => ThemeChoice.system,
          );
          fullRange = m['full'] == true;
          showGrid = m['grid'] == true;
          language = Lang.values.firstWhere(
            (l) => l.name == m['lang'],
            orElse: () => language,
          );
        }
      } catch (_) {}
    }
    S.lang = language;
    notifyListeners();
  }

  void _save() {
    final text = data.encode();
    _writes = _writes.then((_) => _kv.write(habitsStorageKey, text));
    notifyListeners();
  }

  /// Completes when every queued write has finished (used by tests).
  Future<void> flush() => _writes;

  // ---- appearance ----
  void setThemeChoice(ThemeChoice c) {
    themeChoice = c;
    _saveAppearance();
  }

  void setFullRange(bool v) {
    fullRange = v;
    _saveAppearance();
  }

  void setLanguage(Lang l) {
    language = l;
    S.lang = l;
    _saveAppearance();
  }

  void setShowGrid(bool v) {
    showGrid = v;
    _saveAppearance();
  }

  void _saveAppearance() {
    final text = jsonEncode({
      'theme': themeChoice.name,
      'full': fullRange,
      'grid': showGrid,
      'lang': language.name,
    });
    _writes = _writes.then((_) => _kv.write(appearanceStorageKey, text));
    notifyListeners();
  }

  // ---- day navigation ----
  void previousDay() {
    viewedDate = addDays(viewedDate, -1);
    notifyListeners();
  }

  void nextDay() {
    if (viewingToday) return;
    viewedDate = addDays(viewedDate, 1);
    notifyListeners();
  }

  void goToday() {
    viewedDate = today;
    notifyListeners();
  }

  /// Called when the app returns to the foreground: if it was left open past
  /// midnight, jump to the new today.
  void syncToToday() {
    if (viewedDate.compareTo(today) < 0) goToday();
  }

  // ---- habits ----
  String _uid() {
    const chars = '0123456789abcdefghijklmnopqrstuvwxyz';
    return 'h_${List.generate(8, (_) => chars[_random.nextInt(36)]).join()}';
  }

  Habit addHabit({String name = '', String note = '', int minimum = 1}) {
    final h = Habit(
      id: _uid(),
      name: name,
      note: note,
      minimum: max(1, minimum),
      createdAt: today,
    );
    data.habits.add(h);
    // Seed today's record if today is already an active day.
    data.days[today]?[h.id] = 0;
    _save();
    return h;
  }

  void updateHabit(String id, {String? name, String? note, int? minimum}) {
    final h = data.habits.where((x) => x.id == id).firstOrNull;
    if (h == null) return;
    if (name != null) h.name = name;
    if (note != null) h.note = note;
    if (minimum != null) h.minimum = max(1, minimum);
    _save();
  }

  /// History for the habit stays in the data (orphaned, hidden from stats).
  void deleteHabit(String id) {
    data.habits.removeWhere((h) => h.id == id);
    _save();
  }

  /// Drag-and-drop reorder; [newIndex] is the final position.
  void reorderHabit(int oldIndex, int newIndex) {
    if (oldIndex == newIndex ||
        oldIndex < 0 ||
        oldIndex >= data.habits.length ||
        newIndex < 0 ||
        newIndex >= data.habits.length) {
      return;
    }
    data.habits.insert(newIndex, data.habits.removeAt(oldIndex));
    _save();
  }

  /// Removes several habits at once. Their past counts stay in the data.
  void deleteHabits(Set<String> ids) {
    data.habits.removeWhere((h) => ids.contains(h.id));
    _save();
  }

  void moveHabit(String id, int dir) {
    final i = data.habits.indexWhere((h) => h.id == id);
    if (i < 0) return;
    final j = i + dir;
    if (j < 0 || j >= data.habits.length) return;
    data.habits.insert(j, data.habits.removeAt(i));
    _save();
  }

  // ---- counts ----
  int count(String date, String habitId) => data.days[date]?[habitId] ?? 0;

  Map<String, int> _ensureDay(String date) {
    return data.days.putIfAbsent(
      date,
      () => {for (final h in data.habits) h.id: 0},
    );
  }

  void increment(String habitId, [String? date]) {
    final day = _ensureDay(date ?? viewedDate);
    day[habitId] = (day[habitId] ?? 0) + 1;
    _undo.add((date ?? viewedDate, habitId));
    _save();
  }

  /// Takes back the most recent check-in of this session.
  void undo() {
    while (_undo.isNotEmpty) {
      final (date, id) = _undo.removeLast();
      if ((data.days[date]?[id] ?? 0) > 0) {
        data.days[date]![id] = data.days[date]![id]! - 1;
        _save();
        return;
      }
    }
    notifyListeners();
  }

  /// The day record is kept even when it drops back to zero: the person
  /// interacted, so it stays an "active day" for stats.
  void decrement(String habitId, [String? date]) {
    final day = data.days[date ?? viewedDate];
    if (day == null) return;
    final cur = day[habitId] ?? 0;
    if (cur <= 0) return;
    day[habitId] = cur - 1;
    final k = _undo.lastIndexWhere(
      (e) => e.$1 == (date ?? viewedDate) && e.$2 == habitId,
    );
    if (k >= 0) _undo.removeAt(k);
    _save();
  }

  /// Retires the first-run gesture hint once anything has been logged.
  bool get hasEverLogged =>
      data.days.values.any((c) => c.values.any((n) => n > 0));

  void replaceAll(HabitData incoming) {
    data = incoming;
    _save();
  }
}
