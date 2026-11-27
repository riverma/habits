import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../core/store.dart';
import '../ink/icons.dart';
import '../ink/theme.dart';
import '../ink/tokens.dart';
import '../ink/widgets.dart';
import '../strings.dart';
import 'habit_edit.dart';
import 'page.dart';

/// One page for everything about the habit list: drag to reorder, tick to
/// remove several at once, tap a name to edit that habit.
class HabitsEditScreen extends StatefulWidget {
  const HabitsEditScreen({super.key, required this.store});
  final HabitStore store;

  @override
  State<HabitsEditScreen> createState() => _HabitsEditScreenState();
}

class _HabitsEditScreenState extends State<HabitsEditScreen> {
  HabitStore get store => widget.store;

  final Set<String> _picked = {};
  bool _confirm = false;

  @override
  Widget build(BuildContext context) {
    final p = Ink.of(context);
    final t = InkType(p);
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final habits = store.data.habits;
        _picked.removeWhere((id) => !habits.any((h) => h.id == id));
        final n = _picked.length;
        return InkPage(
          title: S.editHabitsTitle,
          onBack: () => Navigator.of(context).pop(),
          bottom: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_confirm && n > 0) ...[
                InkNotice(
                  glyph: InkGlyph.close,
                  message: S.confirmRemove(n),
                  actions: [
                    InkButton(
                      label: S.removeOption,
                      kind: InkButtonKind.danger,
                      onPressed: () {
                        store.deleteHabits(Set.of(_picked));
                        setState(() {
                          _picked.clear();
                          _confirm = false;
                        });
                      },
                    ),
                    InkButton(
                      label: S.keep,
                      onPressed: () => setState(() => _confirm = false),
                    ),
                  ],
                ),
                const SizedBox(height: InkSpace.s3),
              ] else if (n > 0) ...[
                Text(
                  S.selectedCount(n),
                  textAlign: TextAlign.center,
                  style: t.caption,
                ),
                const SizedBox(height: InkSpace.s2),
              ],
              InkButton(
                label: S.removeOption,
                kind: InkButtonKind.danger,
                wide: true,
                onPressed: n == 0 ? null : () => setState(() => _confirm = true),
              ),
            ],
          ),
          children: [
            Text(S.editHabitsHint, style: t.body.copyWith(color: p.secondary)),
            const SizedBox(height: InkSpace.s3),
            const InkRule(strong: true),
            if (habits.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: InkSpace.s6),
                child: Text(
                  S.noHabits,
                  textAlign: TextAlign.center,
                  style: t.lead,
                ),
              ),
            ReorderableList(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: habits.length,
              onReorderItem: store.reorderHabit,
              proxyDecorator: (child, index, animation) =>
                  ColoredBox(color: p.canvas, child: child),
              itemBuilder: (context, i) {
                final h = habits[i];
                final name = h.name.isEmpty ? S.unnamed : h.name;
                final on = _picked.contains(h.id);
                return KeyedSubtree(
                  key: ValueKey(h.id),
                  child: Semantics(
                    customSemanticsActions: {
                      if (i > 0)
                        CustomSemanticsAction(label: S.moveUp): () =>
                            store.moveHabit(h.id, -1),
                      if (i < habits.length - 1)
                        CustomSemanticsAction(label: S.moveDown): () =>
                            store.moveHabit(h.id, 1),
                    },
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: InkSpace.s2,
                          ),
                          child: Row(
                            children: [
                              ReorderableDragStartListener(
                                index: i,
                                child: Semantics(
                                  label: S.moveHandleLabel(name),
                                  child: InkBox(
                                    fill: null,
                                    edge: p.border,
                                    constraints: const BoxConstraints.tightFor(
                                      width: inkHit,
                                      height: inkHit,
                                    ),
                                    child: Center(
                                      child: InkIcon(
                                        InkGlyph.grip,
                                        color: p.body,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              InkPressable(
                                onTap: () => setState(() {
                                  _confirm = false;
                                  if (!_picked.add(h.id)) _picked.remove(h.id);
                                }),
                                semanticLabel: S.selectLabel(name, on),
                                selected: on,
                                builder: (context, pressed) => SizedBox(
                                  width: inkHit + InkSpace.s2,
                                  height: inkHit,
                                  child: Center(child: InkCheckbox(checked: on)),
                                ),
                              ),
                              Expanded(
                                child: InkPressable(
                                  onTap: () => Navigator.of(context).push(
                                    inkRoute(
                                      (_) => HabitEditScreen(
                                        store: store,
                                        habitId: h.id,
                                      ),
                                    ),
                                  ),
                                  semanticLabel: S.editHabitLabel(name),
                                  builder: (context, pressed) => ColoredBox(
                                    color: pressed ? p.selected : p.canvas,
                                    child: _Summary(
                                      name: name,
                                      note: h.note,
                                      goal: h.minimum,
                                      inverted: pressed,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const InkRule(),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

/// A habit's name, note and goal, with an arrow showing it opens the editor.
class _Summary extends StatelessWidget {
  const _Summary({
    required this.name,
    required this.note,
    required this.goal,
    required this.inverted,
  });
  final String name, note;
  final int goal;
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final p = Ink.of(context);
    final t = InkType(p);
    final fg = inverted ? p.onSelected : p.body;
    final sub = inverted ? p.onSelected : p.secondary;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: inkHit),
      child: Row(
        children: [
          const SizedBox(width: InkSpace.s2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: t.h3.copyWith(color: fg)),
                Text(
                  note.isEmpty
                      ? S.goalPerDay(goal)
                      : '${S.goalPerDay(goal)} · $note',
                  style: t.caption.copyWith(color: sub),
                ),
              ],
            ),
          ),
          // Pinned to the right edge; shrinks rather than overflowing with
          // very large text.
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.28,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Row(
                children: [
                  Text(S.editWord, style: t.uiStrong.copyWith(color: fg)),
                  const SizedBox(width: InkSpace.s1),
                  InkIcon(InkGlyph.next, color: fg),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
