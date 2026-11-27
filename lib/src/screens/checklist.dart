import 'package:flutter/widgets.dart';

import '../core/dates.dart';
import '../core/models.dart';
import '../core/store.dart';
import '../ink/icons.dart';
import '../ink/marks.dart';
import '../ink/theme.dart';
import '../ink/tokens.dart';
import '../ink/widgets.dart';
import '../strings.dart';
import 'edit.dart';
import 'habit_edit.dart';
import 'habits_edit.dart';
import 'page.dart';
import 'stats.dart';

class ChecklistScreen extends StatelessWidget {
  const ChecklistScreen({super.key, required this.store});
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final p = Ink.of(context);
    final t = InkType(p);
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final habits = store.data.habits;
        return InkPage(
          title: S.appName,
          actions: [
            InkIconButton(
              glyph: InkGlyph.undo,
              quiet: true,
              label: S.undoLabel,
              onPressed: store.canUndo ? store.undo : null,
            ),
            InkIconButton(
              glyph: InkGlyph.stats,
              label: S.statsLabel,
              onPressed: () => Navigator.of(
                context,
              ).push(inkRoute((_) => StatsScreen(store: store))),
            ),
            InkIconButton(
              glyph: InkGlyph.pen,
              quiet: true,
              label: S.editMenuLabel,
              onPressed: habits.isEmpty
                  ? null
                  : () => Navigator.of(
                      context,
                    ).push(inkRoute((_) => HabitsEditScreen(store: store))),
            ),
            InkIconButton(
              glyph: InkGlyph.gear,
              quiet: true,
              label: S.editLabel,
              onPressed: () => Navigator.of(
                context,
              ).push(inkRoute((_) => EditScreen(store: store))),
            ),
          ],
          children: [
            _DateBar(store: store),
            const SizedBox(height: InkSpace.s4),
            const InkRule(strong: true),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: InkSpace.s2),
              child: Row(
                children: [
                  Expanded(
                    child: Text(S.colName.toUpperCase(), style: t.caption),
                  ),
                  Text(S.colCount.toUpperCase(), style: t.caption),
                ],
              ),
            ),
            const InkRule(),
            if (habits.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: InkSpace.s7),
                child: Column(
                  children: [
                    Text(S.noHabits, style: t.lead),
                    const SizedBox(height: InkSpace.s2),
                    Text(
                      S.noHabitsHint,
                      style: t.body.copyWith(color: p.secondary),
                    ),
                  ],
                ),
              )
            else ...[
              for (final h in habits) ...[
                _HabitRow(store: store, habit: h),
                const InkRule(),
              ],
              if (!store.hasEverLogged)
                Padding(
                  padding: const EdgeInsets.only(top: InkSpace.s3),
                  child: Text(
                    S.sheetHint,
                    textAlign: TextAlign.center,
                    style: t.caption,
                  ),
                ),
            ],
            const SizedBox(height: InkSpace.s4),
            InkButton(
              label: S.addHabit,
              glyph: InkGlyph.plus,
              kind: InkButtonKind.primary,
              wide: true,
              onPressed: () {
                // The habit exists straight away; its editor opens with the
                // name field focused.
                final h = store.addHabit();
                Navigator.of(context).push(
                  inkRoute((_) => HabitEditScreen(store: store, habitId: h.id)),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _DateBar extends StatelessWidget {
  const _DateBar({required this.store});
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final t = InkType(Ink.of(context));
    final key = store.viewedDate;
    return Row(
      children: [
        InkIconButton(
          glyph: InkGlyph.prev,
          label: S.prevDay,
          onPressed: store.previousDay,
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: InkSpace.s2),
            child: Column(
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(
                    formatDateLine(key),
                    textAlign: TextAlign.center,
                    style: t.title,
                  ),
                ),
                Text(
                  formatSubDateLine(key),
                  textAlign: TextAlign.center,
                  style: t.caption,
                ),
                if (!store.viewingToday)
                  InkButton(
                    label: S.backToToday,
                    kind: InkButtonKind.quiet,
                    onPressed: store.goToday,
                  ),
              ],
            ),
          ),
        ),
        InkIconButton(
          glyph: InkGlyph.next,
          label: S.nextDay,
          onPressed: store.viewingToday ? null : store.nextDay,
        ),
      ],
    );
  }
}

class _HabitRow extends StatelessWidget {
  const _HabitRow({required this.store, required this.habit});
  final HabitStore store;
  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final p = Ink.of(context);
    final t = InkType(p);
    final n = store.count(store.viewedDate, habit.id);
    final passed = n >= habit.minimum;
    final name = habit.name.isEmpty ? S.unnamed : habit.name;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: InkSpace.s3),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, c) {
              final countW = (c.maxWidth * 0.46).clamp(148.0, 300.0);
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: InkSpace.s1),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: t.h3),
                          if (habit.note.isNotEmpty)
                            Text(
                              habit.note,
                              style: t.caption.copyWith(height: 1.5),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: InkSpace.s3),
                  SizedBox(
                    width: countW,
                    child: _countBox(p, t, n, passed, name),
                  ),
                ],
              );
            },
          ),
          if (store.showGrid) ...[
            const SizedBox(height: InkSpace.s3),
            Align(
              alignment: Alignment.centerLeft,
              child: HeatmapPanel(
                data: store.data,
                habit: habit,
                today: store.today,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _countBox(InkPalette p, InkType t, int n, bool passed, String name) {
    return InkPressable(
                      // Tap adds one. Long-press (or Backspace/Delete) subtracts.
                      onTap: () => store.increment(habit.id),
                      onLongPress: n > 0
                          ? () => store.decrement(habit.id)
                          : null,
                      onAlt: () => store.decrement(habit.id),
                      semanticLabel: S.goalSemantics(
                        name,
                        n,
                        habit.minimum,
                        passed,
                      ),
                      builder: (context, pressed) {
                        // Goal reached = chosen = inverted fill with a check glyph.
                        final inverted = passed != pressed;
                        final fg = inverted
                            ? (passed ? p.onSuccess : p.onSelected)
                            : p.body;
                        return InkBox(
                          fill: inverted
                              ? (passed ? p.success : p.selected)
                              : null,
                          edge: passed ? p.success : p.border,
                          padding: const EdgeInsets.all(InkSpace.s3),
                          constraints: const BoxConstraints(minHeight: inkHit),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TallyMarks(count: n, color: fg),
                              const SizedBox(height: InkSpace.s1),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '$n / ${habit.minimum}',
                                      style: t.uiStrong.copyWith(color: fg),
                                    ),
                                  ),
                                  if (passed)
                                    InkIcon(
                                      InkGlyph.check,
                                      color: fg,
                                      size: 22,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    );
  }
}
