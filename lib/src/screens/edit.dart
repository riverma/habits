import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/models.dart';
import '../core/store.dart';
import '../ink/icons.dart';
import '../ink/theme.dart';
import '../ink/tokens.dart';
import '../ink/widgets.dart';
import '../storage/backup_io.dart';
import '../strings.dart';
import 'page.dart';

class EditScreen extends StatefulWidget {
  const EditScreen({super.key, required this.store});
  final HabitStore store;

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  HabitStore get store => widget.store;

  String? _focusId; // newly added habit gets the keyboard
  String? _confirmDeleteId;
  HabitData? _pendingImport;
  String? _notice;
  InkGlyph _noticeGlyph = InkGlyph.check;
  final _exportKey = GlobalKey();
  final _keys = {
    for (final k in ['habits', 'appearance', 'about', 'backup']) k: GlobalKey(),
  };

  void _say(String message, {bool error = false}) => setState(() {
    _notice = message;
    _noticeGlyph = error ? InkGlyph.close : InkGlyph.check;
    _pendingImport = null;
  });

  Future<void> _export() async {
    Rect? origin;
    final box = _exportKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null && box.hasSize) {
      origin = box.localToGlobal(Offset.zero) & box.size;
    }
    try {
      // Serialise fresh from the live state so just-made edits are included.
      await exportBackupFile(
        backupFileName(store.today),
        store.data.encode(),
        origin: origin,
      );
      if (mounted) _say(S.exported);
    } catch (_) {
      if (mounted) _say(S.exportFailed, error: true);
    }
  }

  Future<void> _import() async {
    final r = await pickBackupFile();
    if (!mounted) return;
    switch (r.outcome) {
      case PickOutcome.cancelled:
        return;
      case PickOutcome.unreadable:
        return _say(S.unreadable, error: true);
      case PickOutcome.picked:
        Object? json;
        try {
          json = jsonDecode(r.text!);
        } catch (_) {
          return _say(S.notJson, error: true);
        }
        final parsed = HabitData.tryParse(json);
        if (parsed == null) return _say(S.notBackup, error: true);
        setState(() {
          _notice = null;
          _pendingImport = parsed;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Ink.of(context);
    final t = InkType(p);
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final habits = store.data.habits;
        return InkPage(
          title: S.editTitle,
          onBack: () => Navigator.of(context).pop(),
          subHeader: _SectionNav(
            items: [
              (S.habitConfig, _keys['habits']!),
              (S.appearance, _keys['appearance']!),
              (S.information, _keys['about']!),
              (S.backup, _keys['backup']!),
            ],
          ),
          children: [
            KeyedSubtree(key: _keys['habits'], child: Semantics(header: true, child: Text(S.habitConfig, style: t.h2))),
            const SizedBox(height: InkSpace.s3),
            if (habits.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: InkSpace.s5),
                child: Text(
                  S.addFirst,
                  textAlign: TextAlign.center,
                  style: t.body.copyWith(color: p.secondary),
                ),
              ),
            for (var i = 0; i < habits.length; i++) ...[
              _HabitEditor(
                key: ValueKey(habits[i].id),
                store: store,
                habit: habits[i],
                first: i == 0,
                last: i == habits.length - 1,
                autofocus: habits[i].id == _focusId,
                confirming: _confirmDeleteId == habits[i].id,
                onAskDelete: () =>
                    setState(() => _confirmDeleteId = habits[i].id),
                onCancelDelete: () => setState(() => _confirmDeleteId = null),
                onDelete: () {
                  store.deleteHabit(habits[i].id);
                  setState(() => _confirmDeleteId = null);
                },
              ),
              const SizedBox(height: InkSpace.s3),
            ],
            InkButton(
              label: S.addHabit,
              glyph: InkGlyph.plus,
              kind: InkButtonKind.primary,
              wide: true,
              onPressed: () {
                final h = store.addHabit();
                setState(() => _focusId = h.id);
              },
            ),
            const SizedBox(height: InkSpace.s6),
            KeyedSubtree(key: _keys['appearance'], child: Semantics(header: true, child: Text(S.appearance, style: t.h2))),
            const SizedBox(height: InkSpace.s3),
            Wrap(
              spacing: InkSpace.s2,
              runSpacing: InkSpace.s2,
              children: [
                for (final (c, label) in [
                  (ThemeChoice.system, S.themeSystem),
                  (ThemeChoice.paper, S.themePaper),
                  (ThemeChoice.night, S.themeNight),
                ])
                  InkChip(
                    label: label,
                    chosen: store.themeChoice == c,
                    onPressed: () => store.setThemeChoice(c),
                  ),
              ],
            ),
            const SizedBox(height: InkSpace.s3),
            Text(S.language, style: t.label),
            const SizedBox(height: InkSpace.s2),
            Wrap(
              spacing: InkSpace.s2,
              runSpacing: InkSpace.s2,
              children: [
                for (final (l, label) in [
                  (Lang.en, S.english),
                  (Lang.ja, S.japanese),
                  (Lang.romaji, S.romajiName),
                ])
                  InkChip(
                    label: label,
                    chosen: store.language == l,
                    onPressed: () => store.setLanguage(l),
                  ),
              ],
            ),
            const SizedBox(height: InkSpace.s2),
            InkSwitch(
              label: S.fullRange,
              value: store.fullRange,
              onChanged: store.setFullRange,
            ),
            InkSwitch(
              label: S.showGrid,
              value: store.showGrid,
              onChanged: store.setShowGrid,
            ),
            const SizedBox(height: InkSpace.s6),
            const SizedBox(height: InkSpace.s6),
            KeyedSubtree(key: _keys['about'], child: Semantics(header: true, child: Text(S.information, style: t.h2))),
            const SizedBox(height: InkSpace.s2),
            _InfoRow(S.appVersionLabel, appVersion),
            _InfoRow(S.licenseLabel, S.license, url: S.licenseUrl),
            _InfoRow(S.sourceRow, 'GitHub', url: sourceUrl),
            _InfoRow(
              S.privacyRow,
              'hibi.riverma.com/privacy',
              url: S.privacyUrl,
            ),
            _InfoRow(S.websiteRow, 'hibi.riverma.com', url: S.websiteUrl),
            const InkRule(),
            const SizedBox(height: InkSpace.s6),
            KeyedSubtree(key: _keys['backup'], child: Semantics(header: true, child: Text(S.backup, style: t.h2))),
            const SizedBox(height: InkSpace.s2),
            Text(S.backupBlurb, style: t.body),
            const SizedBox(height: InkSpace.s3),
            Wrap(
              spacing: InkSpace.s3,
              runSpacing: InkSpace.s3,
              children: [
                KeyedSubtree(
                  key: _exportKey,
                  child: InkButton(label: S.exportBackup, onPressed: _export),
                ),
                InkButton(label: S.importBackup, onPressed: _import),
              ],
            ),
            if (_notice != null) ...[
              const SizedBox(height: InkSpace.s3),
              InkNotice(message: _notice!, glyph: _noticeGlyph),
            ],
            if (_pendingImport != null) ...[
              const SizedBox(height: InkSpace.s3),
              InkNotice(
                glyph: InkGlyph.pen,
                message: S.confirmReplace(
                  store.data.habits.length,
                  store.data.days.length,
                  _pendingImport!.habits.length,
                  _pendingImport!.days.length,
                ),
                actions: [
                  InkButton(
                    label: S.replace,
                    kind: InkButtonKind.primary,
                    onPressed: () {
                      store.replaceAll(_pendingImport!);
                      _say(S.restored);
                    },
                  ),
                  InkButton(
                    label: S.cancel,
                    onPressed: () => setState(() => _pendingImport = null),
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

class _HabitEditor extends StatefulWidget {
  const _HabitEditor({
    super.key,
    required this.store,
    required this.habit,
    required this.first,
    required this.last,
    required this.autofocus,
    required this.confirming,
    required this.onAskDelete,
    required this.onCancelDelete,
    required this.onDelete,
  });
  final HabitStore store;
  final Habit habit;
  final bool first, last, autofocus, confirming;
  final VoidCallback onAskDelete, onCancelDelete, onDelete;

  @override
  State<_HabitEditor> createState() => _HabitEditorState();
}

class _HabitEditorState extends State<_HabitEditor> {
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
                label: S.moveUp,
                glyph: InkGlyph.up,
                onPressed: widget.first ? null : () => s.moveHabit(h.id, -1),
              ),
              InkButton(
                label: S.moveDown,
                glyph: InkGlyph.down,
                onPressed: widget.last ? null : () => s.moveHabit(h.id, 1),
              ),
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

/// One label/value row in Information. With a [url] the value is a link.
class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value, {this.url});
  final String label, value;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final p = Ink.of(context);
    final t = InkType(p);
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: InkSpace.s2),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: inkHit - 2 * InkSpace.s2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: Text(label, style: t.ui)),
            const SizedBox(width: InkSpace.s3),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: url == null
                    ? t.uiStrong
                    : t.uiStrong.copyWith(
                        decoration: TextDecoration.underline,
                        decorationColor: p.body,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
    return Column(
      children: [
        const InkRule(),
        if (url == null)
          row
        else
          InkPressable(
            onTap: () => launchUrl(
              Uri.parse(url!),
              mode: LaunchMode.externalApplication,
            ),
            semanticLabel: '$label: $value',
            builder: (context, pressed) => row,
          ),
      ],
    );
  }
}

/// A horizontal row of chips that scroll the page to a section.
class _SectionNav extends StatelessWidget {
  const _SectionNav({required this.items});
  final List<(String, GlobalKey)> items;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: S.sections,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: InkSpace.s4,
          vertical: InkSpace.s3,
        ),
        child: Row(
          children: [
            for (final (label, key) in items) ...[
              InkChip(
                label: label,
                chosen: false,
                onPressed: () {
                  final c = key.currentContext;
                  if (c != null) Scrollable.ensureVisible(c);
                },
              ),
              const SizedBox(width: InkSpace.s2),
            ],
          ],
        ),
      ),
    );
  }
}
