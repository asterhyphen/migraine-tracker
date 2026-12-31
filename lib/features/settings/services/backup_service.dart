import 'dart:io';

import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:migraine_tracker/core/utils/date_utils.dart';
import 'package:migraine_tracker/features/tracker/models/migraine_entry.dart';

class BackupImportResult {
  const BackupImportResult({required this.entries, required this.cancelled});

  final List<MigraineEntry> entries;
  final bool cancelled;
}

class BackupExportResult {
  const BackupExportResult({this.path, required this.cancelled});

  final String? path;
  final bool cancelled;
}

/// Handles CSV import/export of migraine entries completely on-device.
class BackupService {
  const BackupService();

  Future<BackupImportResult> pickAndParseCsv() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
    );
    if (result == null || result.files.single.path == null) {
      return const BackupImportResult(entries: [], cancelled: true);
    }

    final file = File(result.files.single.path!);
    final content = await file.readAsString();
    final rows = const CsvToListConverter(eol: '\n').convert(content);
    if (rows.isEmpty) {
      return const BackupImportResult(entries: [], cancelled: false);
    }

    final startIndex = _looksLikeHeader(rows.first) ? 1 : 0;
    final entries = <MigraineEntry>[];
    for (int i = startIndex; i < rows.length; i++) {
      final row = rows[i];
      if (row.length < 6) continue;
      final entry = _entryFromRow(row);
      if (entry != null) entries.add(entry);
    }
    return BackupImportResult(entries: entries, cancelled: false);
  }

  Future<BackupExportResult> exportToCsv(List<MigraineEntry> entries) async {
    final rows = <List<dynamic>>[
      [
        'date',
        'had_migraine',
        'intensity',
        'painkillers',
        'notes',
        'causes',
        'outcome',
      ],
    ];

    for (final entry in entries) {
      rows.add([
        formatDdMmYyyy(entry.date),
        entry.hadMigraine ? 1 : 0,
        entry.intensity,
        entry.painkillers ? 1 : 0,
        entry.notes,
        entry.causes.join('|'),
        entry.outcome.value,
      ]);
    }

    final csv = const ListToCsvConverter().convert(rows);
    final dir = await _resolveDownloadDir();
    if (dir == null) {
      return const BackupExportResult(path: null, cancelled: false);
    }

    final timestamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '')
        .replaceAll('-', '')
        .replaceAll('.', '');
    final path = '${dir.path}/migraine_export_$timestamp.csv';
    await dir.create(recursive: true);
    final file = File(path);
    await file.writeAsString(csv);
    return BackupExportResult(path: path, cancelled: false);
  }

  bool _looksLikeHeader(List<dynamic> row) {
    if (row.isEmpty) return false;
    return row.first.toString().toLowerCase().contains('date');
  }

  MigraineEntry? _entryFromRow(List<dynamic> row) {
    try {
      final parsedDate = parseFlexibleDate(row[0].toString());
      if (parsedDate == null) return null;
      final hadMigraine = row[1].toString() == '1';
      final intensity = int.tryParse(row[2].toString()) ?? 0;
      final painkillers = row[3].toString() == '1';
      final notes = row[4].toString();
      final causes = row[5]
          .toString()
          .split('|')
          .where((c) => c.isNotEmpty)
          .toList();
      final outcome = row.length >= 7
          ? MigraineOutcome.fromString(row[6].toString())
          : MigraineOutcome.unknown;
      return MigraineEntry(
        date: parsedDate,
        hadMigraine: hadMigraine,
        intensity: intensity,
        painkillers: painkillers,
        notes: notes,
        causes: causes,
        outcome: outcome,
      );
    } catch (_) {
      return null;
    }
  }

  Future<Directory?> _resolveDownloadDir() async {
    if (Platform.isAndroid) {
      final preferred = Directory('/storage/emulated/0/Download');
      try {
        await preferred.create(recursive: true);
        if (await preferred.exists()) return preferred;
      } catch (_) {}

      final status = await Permission.storage.request();
      if (status.isGranted) {
        final candidates = await getExternalStorageDirectories(
          type: StorageDirectory.downloads,
        );
        if (candidates != null && candidates.isNotEmpty) {
          return candidates.first;
        }
      }
      return getExternalStorageDirectory();
    }

    if (Platform.isIOS) {
      return getApplicationDocumentsDirectory();
    }
    return getDownloadsDirectory();
  }
}
