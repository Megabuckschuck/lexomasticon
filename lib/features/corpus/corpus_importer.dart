import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:lexomasticon/features/corpus/corpus_cubit.dart';
import 'package:lexomasticon/features/corpus/domain/corpus_import.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/corpus/imported_corpus_store.dart';

/// Opens the Files picker (several files at once), reads each one as text.
Future<List<PickedFile>> pickCorpusFiles() async {
  final List<PlatformFile> files = await FilePicker.pickFiles();
  return <PickedFile>[
    for (final PlatformFile f in files)
      (name: f.name, source: await _readText(f)),
  ];
}

Future<String?> _readText(PlatformFile file) async {
  try {
    return utf8.decode(await file.readAsBytes());
  } catch (error) {
    debugPrint('pickCorpusFiles: ${file.name} unreadable: $error');
    return null;
  }
}

/// Adds picked entry files to the library on this iPad: checks each one,
/// saves the good ones and reloads the library.
class CorpusImporter {
  CorpusImporter({
    required this.corpus,
    required this.store,
    this.pick = pickCorpusFiles,
  });

  final CorpusCubit corpus;
  final ImportedCorpusStore store;
  final Future<List<PickedFile>> Function() pick;

  /// The report, or null when nothing was picked. Throws only when saving
  /// or reloading fails; the library then stays as it was before.
  Future<ImportPlan?> run() async {
    final List<PickedFile> picked = await pick();
    if (picked.isEmpty) {
      return null;
    }
    final Set<String> ids = <String>{
      for (final e in (await corpus.ready)?.entries ?? const <Entry>[]) e.id,
    };
    final ImportPlan plan = planImport(
      picked,
      saved: await store.load(),
      existingIds: ids,
    );
    if (plan.writes.isNotEmpty) {
      try {
        await store.save(plan.writes);
        await corpus.reload();
      } catch (error) {
        debugPrint('CorpusImporter: import failed: $error');
        rethrow;
      }
    }
    return plan;
  }
}
