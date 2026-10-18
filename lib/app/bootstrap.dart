import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:lexomasticon/app/app.dart';
import 'package:lexomasticon/core/design/design_config_loader.dart';
import 'package:lexomasticon/core/design/design_edits_store.dart';
import 'package:lexomasticon/features/corpus/corpus_cubit.dart';
import 'package:lexomasticon/features/corpus/corpus_repository.dart';
import 'package:lexomasticon/features/entries/entry_count_repository.dart';
import 'package:lexomasticon/features/recent_words/recent_words_store.dart';

/// Loads the design config (defaults + optional JSON override + saved
/// Design Panel edits) and the Recent Words trail, then starts the app.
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
  final corpus = CorpusCubit(AssetCorpusRepository());
  runApp(
    LexomasticonApp(
      initialConfig: config,
      corpus: corpus,
      designEdits: edits,
      saveDesignEdits: editsStore.save,
      recentWords: recentWords,
      saveRecentWords: recentWordsStore.save,
      entryCountRepository: CorpusEntryCountRepository(corpus),
    ),
  );
  unawaited(corpus.load());
}
