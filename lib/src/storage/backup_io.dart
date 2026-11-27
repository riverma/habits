/// Export and import of backup files.
library;

import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:file_picker/file_picker.dart';

import 'backup_export_native.dart'
    if (dart.library.js_interop) 'backup_export_web.dart'
    as exporter;

String backupFileName(String today) => 'riverma-habits-$today.json';

/// Saves or shares [content]. Web downloads it; phones open the share sheet
/// (which includes "Save to Files"). [origin] anchors the iPad share popover.
Future<void> exportBackupFile(String name, String content, {Rect? origin}) =>
    exporter.exportFile(name, Uint8List.fromList(utf8.encode(content)), origin);

enum PickOutcome { picked, cancelled, unreadable }

class PickResult {
  const PickResult(this.outcome, [this.text]);
  final PickOutcome outcome;
  final String? text;
}

Future<PickResult> pickBackupFile() async {
  try {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (files.isEmpty) return const PickResult(PickOutcome.cancelled);
    final bytes = await files.first.readAsBytes();
    return PickResult(
      PickOutcome.picked,
      utf8.decode(bytes, allowMalformed: true),
    );
  } catch (_) {
    return const PickResult(PickOutcome.unreadable);
  }
}
