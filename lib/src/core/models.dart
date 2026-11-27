/// Data model. The JSON shape is the web app's backup format (version 1):
///
///   { "version": 1,
///     "habits": [ {id, name, note, minimum, createdAt} ],
///     "days":   { "YYYY-MM-DD": { "counts": { habitId: int } } } }
///
/// Unknown fields are preserved so a backup round-trips without loss.
library;

import 'dart:convert';

int _toInt(Object? v, {int fallback = 0}) {
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v) ?? fallback;
  return fallback;
}

class Habit {
  Habit({
    required this.id,
    this.name = '',
    this.note = '',
    this.minimum = 1,
    this.createdAt = '',
    Map<String, Object?>? extra,
  }) : extra = extra ?? {};

  final String id;
  String name;
  String note;
  int minimum;
  String createdAt;
  final Map<String, Object?> extra;

  static const _known = {'id', 'name', 'note', 'minimum', 'createdAt'};

  /// Returns null when the entry has no usable id.
  static Habit? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    if (id == null || '$id'.isEmpty) return null;
    final minimum = _toInt(raw['minimum'], fallback: 1);
    return Habit(
      id: '$id',
      name: raw['name'] is String ? raw['name'] as String : '',
      note: raw['note'] is String ? raw['note'] as String : '',
      minimum: minimum < 1 ? 1 : minimum,
      createdAt: raw['createdAt'] is String ? raw['createdAt'] as String : '',
      extra: {
        for (final e in raw.entries)
          if (!_known.contains(e.key)) '${e.key}': e.value,
      },
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'note': note,
    'minimum': minimum,
    'createdAt': createdAt,
    ...extra,
  };
}

class HabitData {
  HabitData({List<Habit>? habits, Map<String, Map<String, int>>? days})
    : habits = habits ?? [],
      days = days ?? {};

  final List<Habit> habits;

  /// dateKey -> habitId -> count. A day that exists is an "active day".
  /// Counts for deleted habits stay as orphans, exactly like the web app.
  final Map<String, Map<String, int>> days;

  /// Same rules as the web app's import check. Returns null if not a backup.
  static HabitData? tryParse(Object? parsed) {
    if (parsed is! Map) return null;
    final v = parsed['version'];
    if (v is! num || v != 1) return null;
    final h = parsed['habits'];
    final d = parsed['days'];
    if (h is! List || d is! Map) return null;
    final out = HabitData();
    for (final e in h) {
      final habit = Habit.fromJson(e);
      if (habit != null) out.habits.add(habit);
    }
    for (final e in d.entries) {
      final counts = <String, int>{};
      final rec = e.value;
      if (rec is Map && rec['counts'] is Map) {
        for (final c in (rec['counts'] as Map).entries) {
          counts['${c.key}'] = _toInt(c.value);
        }
      }
      out.days['${e.key}'] = counts;
    }
    return out;
  }

  static HabitData? tryParseString(String text) {
    try {
      return tryParse(jsonDecode(text));
    } catch (_) {
      return null;
    }
  }

  Map<String, Object?> toJson() => {
    'version': 1,
    'habits': [for (final h in habits) h.toJson()],
    'days': {
      for (final e in days.entries) e.key: {'counts': e.value},
    },
  };

  /// Pretty JSON, 2-space indent: byte-compatible with the web export.
  String encode() => const JsonEncoder.withIndent('  ').convert(toJson());
}
