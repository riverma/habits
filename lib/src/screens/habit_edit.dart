import 'package:flutter/widgets.dart';

import '../core/models.dart';
import '../core/store.dart';
import '../ink/icons.dart';
import '../ink/theme.dart';
import '../ink/tokens.dart';
import '../ink/widgets.dart';
import '../strings.dart';
import 'page.dart';

/// Edits one habit: name, note, daily goal, order, delete.
class HabitEditScreen extends StatefulWidget {
  const HabitEditScreen({super.key, required this.store, required this.habitId});
  final HabitStore store;
  final String habitId;

  @override
  State<HabitEditScreen> createState() => _HabitEditScreenState();
}

class _HabitEditScreenState extends State<HabitEditScreen> {
  bool _confirming = false;

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final habits = store.data.habits;
        final i = habits.indexWhere((h) => h.id == widget.habitId);
        if (i < 0) {
          // Deleted: leave once this frame is done.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            }
          });
          return const SizedBox.shrink();
        }
        return InkPage(
          title: S.editHabitTitle,
          onBack: () => Navigator.of(context).pop(),
          children: [
            HabitEditor(
              key: ValueKey(widget.habitId),
              store: store,
              habit: habits[i],
              autofocus: habits[i].name.isEmpty,
              confirming: _confirming,
              onAskDelete: () => setState(() => _confirming = true),
              onCancelDelete: () => setState(() => _confirming = false),
              onDelete: () => store.deleteHabit(widget.habitId),
            ),
            const SizedBox(height: InkSpace.s4),
            // Edits are stored as you type; Save is the explicit way to finish.
            InkButton(
              label: S.save,
              glyph: InkGlyph.check,
              kind: InkButtonKind.primary,
              wide: true,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }
}

class HabitEditor extends StatefulWidget {
  const HabitEditor({
    super.key,
    required this.store,
    required this.habit,
    required this.autofocus,
    required this.confirming,
    required this.onAskDelete,
    required this.onCancelDelete,
    required this.onDelete,
  });
  final HabitStore store;
  final Habit habit;
  final bool autofocus, confirming;
  final VoidCallback onAskDelete, onCancelDelete, onDelete;

  @override
  State<HabitEditor> createState() => HabitEditorState();
}

class HabitEditorState extends State<HabitEditor> {
  late final _name = TextEditingController(text: widget.habit.name);
  late final _note = TextEditingController(text: widget.habit.note);

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = InkType(Ink.of(context));
    final h = widget.habit;
    final s = widget.store;
    return InkCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkField(
            label: S.habitName,
            controller: _name,
            autofocus: widget.autofocus,
            onChanged: (v) => s.updateHabit(h.id, name: v),
          ),
          const SizedBox(height: InkSpace.s3),
          InkField(
            label: S.habitNote,
            controller: _note,
            onChanged: (v) => s.updateHabit(h.id, note: v),
          ),
          const SizedBox(height: InkSpace.s3),
          Text(S.goal, style: t.label),
          const SizedBox(height: InkSpace.s1 + 2),
          Row(
            children: [
              InkIconButton(
                glyph: InkGlyph.minus,
                label: S.decreaseGoal,
                onPressed: h.minimum > 1
                    ? () => s.updateHabit(h.id, minimum: h.minimum - 1)
                    : null,
              ),
              SizedBox(
                width: 64,
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    '${h.minimum}',
                    textAlign: TextAlign.center,
                    style: t.figure,
                  ),
                ),
              ),
              InkIconButton(
                glyph: InkGlyph.plus,
                label: S.increaseGoal,
                onPressed: () => s.updateHabit(h.id, minimum: h.minimum + 1),
              ),
            ],
          ),
          const SizedBox(height: InkSpace.s4),
          Wrap(
            spacing: InkSpace.s2,
            runSpacing: InkSpace.s2,
            children: [
              InkButton(
                label: S.delete,
                glyph: InkGlyph.close,
                onPressed: widget.onAskDelete,
              ),
            ],
          ),
          if (widget.confirming) ...[
            const SizedBox(height: InkSpace.s3),
            InkNotice(
              glyph: InkGlyph.close,
              message: S.confirmDelete(h.name.isEmpty ? 'this habit' : h.name),
              actions: [
                InkButton(
                  label: S.delete,
                  kind: InkButtonKind.primary,
                  onPressed: widget.onDelete,
                ),
                InkButton(label: S.keep, onPressed: widget.onCancelDelete),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

