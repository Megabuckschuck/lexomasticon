import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Entry files added on the iPad, kept as `<id>.md` in the app's own
/// Documents folder so they survive restarts and app updates.
class ImportedCorpusStore {
  ImportedCorpusStore({Future<Directory> Function()? baseDir})
    : _baseDir = baseDir ?? getApplicationDocumentsDirectory;

  static const String folder = 'imported';

  final Future<Directory> Function() _baseDir;

  Future<Directory> _dir() async =>
      Directory('${(await _baseDir()).path}/$folder');

  /// id → source. Empty when nothing was imported; an unreadable file is
  /// skipped.
  Future<Map<String, String>> load() async {
    final Directory dir = await _dir();
    if (!dir.existsSync()) {
      return <String, String>{};
    }
    final Map<String, String> out = <String, String>{};
    for (final File f in dir.listSync().whereType<File>()) {
      final String name = f.uri.pathSegments.last;
      if (!name.endsWith('.md')) {
        continue;
      }
      try {
        out[name.substring(0, name.length - '.md'.length)] = await f
            .readAsString();
      } catch (error) {
        debugPrint('ImportedCorpusStore: skipped $name: $error');
      }
    }
    return out;
  }

  /// Writes each id → source; an existing file with that id is replaced.
  Future<void> save(Map<String, String> sources) async {
    final Directory dir = await _dir();
    await dir.create(recursive: true);
    for (final MapEntry<String, String> e in sources.entries) {
      await File('${dir.path}/${e.key}.md').writeAsString(e.value);
    }
  }
}
