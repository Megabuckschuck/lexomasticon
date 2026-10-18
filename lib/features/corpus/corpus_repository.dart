import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:lexomasticon/features/corpus/domain/corpus_index.dart';

/// Where the word library comes from.
abstract interface class CorpusRepository {
  Future<CorpusIndex> load();
}

/// The library bundled under `assets/corpus/` (see tool/sync_corpus.dart).
class AssetCorpusRepository implements CorpusRepository {
  AssetCorpusRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static const String prefix = 'assets/corpus/';

  final AssetBundle _bundle;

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
    final List<CorpusFile> files = <CorpusFile>[];
    for (final String key in keys) {
      try {
        files.add((name: key, source: await _bundle.loadString(key)));
      } catch (error) {
        debugPrint('AssetCorpusRepository: skipped $key: $error');
      }
    }
    return Isolate.run(() => buildCorpusIndex(files));
  }
}
