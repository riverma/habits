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

  HabitData? _pendingImport;
  String? _notice;
  InkGlyph _noticeGlyph = InkGlyph.check;
  final _exportKey = GlobalKey();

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
        return InkPage(
          title: S.editTitle,
          onBack: () => Navigator.of(context).pop(),
          children: [
            Semantics(header: true, child: Text(S.appearance, style: t.h2)),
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
            Semantics(header: true, child: Text(S.backup, style: t.h2)),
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
            const SizedBox(height: InkSpace.s6),
            Semantics(header: true, child: Text(S.information, style: t.h2)),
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
          ],
        );
      },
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
