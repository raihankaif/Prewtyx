import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:prewtyx/domain/models/movie_source.dart';

/// Format-agnostic backup/restore service using Android SAF (zero permissions).
class SourceBackupService {
  /// Serializes sources into a portable JSON backup string.
  String encodeSources(List<MovieSource> sources) {
    final payload = <String, dynamic>{
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'sources': sources.map((s) => s.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Parses either a wrapped backup object or a raw JSON list of sources.
  List<MovieSource> decodeSources(String rawJson) {
    final decoded = jsonDecode(rawJson);
    final List<dynamic> list;
    if (decoded is Map && decoded['sources'] is List) {
      list = decoded['sources'] as List<dynamic>;
    } else if (decoded is List) {
      list = decoded;
    } else {
      throw const FormatException('Invalid backup format.');
    }

    final parsed = <MovieSource>[];
    for (final item in list) {
      if (item is! Map) continue;
      final source = MovieSource.fromJson(Map<String, dynamic>.from(item));
      if (source.name.trim().isNotEmpty && source.url.trim().isNotEmpty) {
        final safeId = source.id.trim().isNotEmpty
            ? source.id.trim()
            : 'imported-${DateTime.now().microsecondsSinceEpoch}-${parsed.length}';
        parsed.add(source.copyWith(id: safeId));
      }
    }
    if (parsed.isEmpty) {
      throw const FormatException('No valid sources found in backup.');
    }
    return parsed;
  }

  /// Exports sources via system save dialog (SAF; requires no storage permission).
  Future<bool> exportToFile(List<MovieSource> sources) async {
    final jsonString = encodeSources(sources);
    final bytes = Uint8List.fromList(utf8.encode(jsonString));
    final savedPath = await FilePicker.saveFile(
      dialogTitle: 'Export Sources',
      fileName: 'prewtyx_sources_backup.json',
      bytes: bytes,
    );
    return savedPath != null;
  }

  /// Picks and parses a backup file via system file picker (SAF; zero permissions).
  Future<List<MovieSource>?> importFromFile() async {
    final files = await FilePicker.pickFiles(
      dialogTitle: 'Import Sources',
      type: FileType.any,
    );
    if (files.isEmpty) {
      return null;
    }
    final file = files.first;
    final path = file.path;
    if (path == null) {
      throw const FormatException('Unable to read selected file.');
    }
    final bytes = await File(path).readAsBytes();
    final content = utf8.decode(bytes);
    return decodeSources(content);
  }
}
