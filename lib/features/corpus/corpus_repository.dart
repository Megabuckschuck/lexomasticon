import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:lexomasticon/features/corpus/domain/corpus_index.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';

/// Where the word library comes from.
abstract interface class CorpusRepository {
  Future<CorpusIndex> load();
}

/// The library bundled under `assets/corpus/` (see tool/sync_corpus.dart),
/// plus the files added on the iPad ([imported], id → source). An imported
/// file replaces the bundled entry with the same id.
class AssetCorpusRepository implements CorpusRepository {
  AssetCorpusRepository({AssetBundle? bundle, this.imported})
    : _bundle = bundle ?? rootBundle;

  static const String prefix = 'assets/corpus/';

  final AssetBundle _bundle;
  final Future<Map<String, String>> Function()? imported;

  /// Throws only when the asset list itself can't be read; an unreadable
  /// file is skipped.
  @override
  Future<CorpusIndex> load() async {
    final AssetManifest manifest = await AssetManifest.loadFromAssetBundle(
      _bundle,
    );
    final List<String> keys =
        manifest
            .listAssets()
            .where((k) => k.startsWith(prefix) && k.endsWith('.md'))
            .toList()
          ..sort();
    final Map<String, String> added = await _importedOrEmpty();
    final List<CorpusFile> files = <CorpusFile>[
      for (final e in added.entries) (name: '${e.key}.md', source: e.value),
    ];
    for (final String key in keys) {
      if (added.containsKey(slugForFileName(key))) {
        continue;
      }
      try {
        files.add((name: key, source: await _bundle.loadString(key)));
      } catch (error) {
        debugPrint('AssetCorpusRepository: skipped $key: $error');
      }
    }
    return Isolate.run(() => buildCorpusIndex(files));
  }

  /// A broken import folder must not take the bundled library down with it.
  Future<Map<String, String>> _importedOrEmpty() async {
    try {
      return await imported?.call() ?? const <String, String>{};
    } catch (error) {
      debugPrint('AssetCorpusRepository: imported files skipped: $error');
      return const <String, String>{};
    }
  }
}
