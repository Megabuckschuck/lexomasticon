import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:lexomasticon/app/app.dart';
import 'package:lexomasticon/core/design/design_config_loader.dart';
import 'package:lexomasticon/core/design/design_edits_store.dart';
import 'package:lexomasticon/features/corpus/corpus_cubit.dart';
import 'package:lexomasticon/features/corpus/corpus_importer.dart';
import 'package:lexomasticon/features/corpus/corpus_repository.dart';
import 'package:lexomasticon/features/corpus/imported_corpus_store.dart';
import 'package:lexomasticon/features/entries/entry_count_repository.dart';
import 'package:lexomasticon/features/images/built_in_image_key.dart';
import 'package:lexomasticon/features/poetry/data/apple_poem_writer.dart';
import 'package:lexomasticon/features/poetry/everyday_words.dart';
import 'package:lexomasticon/features/recent_words/recent_words_store.dart';

/// Loads the design config (defaults + optional JSON override + saved
/// Design Panel edits), the Recent Words trail and the built-in image key,
/// then starts the app. Words added on the iPad join the bundled library.
/// The word library loads right after the first frame, so home never waits.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = await DesignConfigLoader(
    readAsset: rootBundle.loadString,
  ).load();
  const editsStore = DesignEditsStore();
  final edits = await editsStore.load();
  const recentWordsStore = RecentWordsStore();
  final recentWords = await recentWordsStore.load();
  final imageKey = await loadBuiltInImageKey(rootBundle);
  final everydayWords = await loadEverydayWords(rootBundle);
  final importedStore = ImportedCorpusStore();
  final corpus = CorpusCubit(
    AssetCorpusRepository(imported: importedStore.load),
  );
  runApp(
    LexomasticonApp(
      initialConfig: config,
      corpus: corpus,
      designEdits: edits,
      saveDesignEdits: editsStore.save,
      recentWords: recentWords,
      saveRecentWords: recentWordsStore.save,
      entryCountRepository: CorpusEntryCountRepository(corpus),
      importer: CorpusImporter(corpus: corpus, store: importedStore),
      imageKey: imageKey,
      poemWriter: const AppleOnDevicePoemWriter(),
      everydayWords: everydayWords,
    ),
  );
  unawaited(corpus.load());
}
