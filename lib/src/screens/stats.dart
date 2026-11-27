import 'package:flutter/widgets.dart';

import '../core/dates.dart';
import '../core/stats.dart';
import '../core/store.dart';
import '../ink/marks.dart';
import '../ink/theme.dart';
import '../ink/tokens.dart';
import '../ink/widgets.dart';
import '../strings.dart';
import 'page.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key, required this.store});
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final p = Ink.of(context);
    final t = InkType(p);
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final data = store.data;
        final o = overallStats(data);
        return InkPage(
          title: S.statsTitle,
          onBack: () => Navigator.of(context).pop(),
          children: [
            if (o.totalActiveDays == 0)
              Text(S.statsEmpty, style: t.body.copyWith(color: p.secondary))
            else
              Semantics(
                container: true,
                child: Column(
                  children: [
                    Text(
                      '${o.passRate}%',
                      style: t.title.copyWith(fontSize: 56, height: 1.1),
                    ),
                    Text(S.overallLabel, style: t.uiStrong),
                    const SizedBox(height: InkSpace.s1),
                    Text(
                      '${S.daysCount(o.totalActiveDays)}'
                      '${o.firstKey != null ? ' · ${formatDateLine(o.firstKey!)} – ${formatDateLine(o.lastKey!)}' : ''}',
                      textAlign: TextAlign.center,
                      style: t.caption,
                    ),
                  ],
                ),
              ),
            const SizedBox(height: InkSpace.s5),
            if (data.habits.isEmpty)
              Text(S.noHabitsStats, style: t.body.copyWith(color: p.secondary)),
            for (final h in data.habits) ...[
              _HabitStatsCard(store: store, habitId: h.id),
              const SizedBox(height: InkSpace.s4),
            ],
            Text(
              S.statsFootnote,
              textAlign: TextAlign.center,
              style: t.caption,
            ),
          ],
        );
      },
    );
  }
}

class _HabitStatsCard extends StatelessWidget {
  const _HabitStatsCard({required this.store, required this.habitId});
  final HabitStore store;
  final String habitId;

  @override
  Widget build(BuildContext context) {
    final p = Ink.of(context);
    final t = InkType(p);
    final habit = store.data.habits.firstWhere((h) => h.id == habitId);
    final s = statsForHabit(store.data, habit);
    Widget cell(String big, String label) => Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: InkSpace.s2),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(big, style: t.figure),
            ),
            Text(label, textAlign: TextAlign.center, style: t.caption),
          ],
        ),
      ),
    );
    return InkCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              habit.name.isEmpty ? S.unnamed : habit.name,
              style: t.h2,
            ),
          ),
          if (habit.note.isNotEmpty) Text(habit.note, style: t.caption),
          const SizedBox(height: InkSpace.s3),
          const InkRule(),
          Row(
            children: [
              cell('${s.passRate}%', S.passRate),
              cell('${s.currentStreak}', S.currentStreak),
              cell('${s.longestStreak}', S.longestStreak),
            ],
          ),
          const InkRule(),
          Row(
            children: [
              cell('${s.totalReps}', S.totalReps),
              cell(s.avgPerDay, S.avgPerDay),
              cell('${s.totalActiveDays}', S.trackedDays),
            ],
          ),
          const InkRule(),
          const SizedBox(height: InkSpace.s3),
          Text(S.last10Weeks, style: t.caption),
          const SizedBox(height: InkSpace.s2),
          Heatmap(data: store.data, habit: habit, today: store.today),
          const SizedBox(height: InkSpace.s3),
          Wrap(
            spacing: InkSpace.s4,
            runSpacing: InkSpace.s1,
            children: [
              _Key(p.success, null, S.legendMet),
              _Key(p.mark, null, S.legendMissed),
              _Key(null, p.rule, S.legendNone),
            ],
          ),
        ],
      ),
    );
  }
}

class _Key extends StatelessWidget {
  const _Key(this.fill, this.edge, this.label);
  final Color? fill, edge;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = InkType(Ink.of(context));
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: fill,
            border: edge == null ? null : Border.all(color: edge!),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: InkSpace.s2),
        Flexible(child: Text(label, style: t.caption)),
      ],
    );
  }
}
