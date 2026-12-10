import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/app/app.dart';
import 'package:lexomasticon/core/design/design_config.dart';
import 'package:lexomasticon/core/design/design_config_cubit.dart';
import 'package:lexomasticon/core/design/design_defaults.dart';
import 'package:lexomasticon/features/corpus/corpus_cubit.dart';
import 'package:lexomasticon/features/corpus/corpus_importer.dart';
import 'package:lexomasticon/features/corpus/corpus_repository.dart';
import 'package:lexomasticon/features/corpus/domain/corpus_index.dart';
import 'package:lexomasticon/features/entries/entry_count_repository.dart';
import 'package:lexomasticon/features/images/image_search.dart';
import 'package:lexomasticon/features/poetry/everyday_words.dart';
import 'package:lexomasticon/features/poetry/poem_writer.dart';
import 'package:lexomasticon/features/recent_words/recent_words_cubit.dart';

/// iPad Pro 11" logical sizes plus a compact (Split View / resizable) window.
const Size kIpadPortrait = Size(834, 1194);
const Size kIpadLandscape = Size(1194, 834);
const Size kCompactWindow = Size(507, 694);

/// A repository that returns a fixed value.
class FixedEntryCountRepository implements EntryCountRepository {
  const FixedEntryCountRepository(this.value);

  final int? value;

  @override
  Future<int?> countEntries() async => value;
}

/// Serves a fixed index, or fails when [index] is null.
class FixedCorpusRepository implements CorpusRepository {
  const FixedCorpusRepository(this.index);

  final CorpusIndex? index;

  @override
  Future<CorpusIndex> load() async => index ?? (throw StateError('no corpus'));
}

/// The real bundled library, read from assets/corpus/ with dart:io (no
/// isolate, so it works inside widget tests).
final CorpusIndex kTestCorpus = buildCorpusIndex(<CorpusFile>[
  for (final f in Directory('assets/corpus').listSync().whereType<File>())
    if (f.path.endsWith('.md')) (name: f.path, source: f.readAsStringSync()),
]);

/// The real everyday seed words, read with dart:io.
final EverydayWords kTestEverydayWords = EverydayWords(
  File(
    everydayWordsAsset,
  ).readAsLinesSync().where((String w) => w.isNotEmpty).toList(),
);

/// Pumps [LexomasticonApp] in a fake iPad view of logical [size].
///
/// Safe-area insets are 24 top / 20 bottom (logical). [keyboard] is the
/// software-keyboard height in logical pixels (0 = no keyboard). [corpus]
/// defaults to the real bundled library.
Future<void> pumpLexomasticon(
  WidgetTester tester, {
  required Size size,
  DesignConfig? config,
  EntryCountRepository? repo,
  CorpusRepository? corpus,
  double keyboard = 0,
  Map<String, Object?> designEdits = const <String, Object?>{},
  DesignEditsSaver? saveDesignEdits,
  List<RecentWord> recentWords = const <RecentWord>[],
  CorpusImporter Function(CorpusCubit corpus)? importer,
  String imageKey = '',
  ImageSearch Function(String key)? imageSearch,
  PoemWriter poemWriter = const NoPoemWriter(),
  bool loadCorpus = true,
}) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = size * 2;
  tester.view.padding = const FakeViewPadding(top: 48, bottom: 40);
  tester.view.viewInsets = FakeViewPadding(bottom: keyboard * 2);
  addTearDown(tester.view.reset);

  final cubit = CorpusCubit(corpus ?? FixedCorpusRepository(kTestCorpus));
  addTearDown(cubit.close);
  await tester.pumpWidget(
    LexomasticonApp(
      initialConfig: config ?? kDefaultDesignConfig,
      corpus: cubit,
      entryCountRepository: repo ?? CorpusEntryCountRepository(cubit),
      designEdits: designEdits,
      saveDesignEdits: saveDesignEdits,
      recentWords: recentWords,
      importer: importer?.call(cubit),
      imageKey: imageKey,
      imageSearch: imageSearch ?? (_) => const NoImageSearch(),
      poemWriter: poemWriter,
      // The real page needs the iPad's web view; this shows the asset path.
      extraViewer: (String asset) => Text(asset),
      everydayWords: kTestEverydayWords,
    ),
  );
  // loadCorpus false: the library stays loading; the test calls load().
  if (loadCorpus) {
    await cubit.load();
  }
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

/// The defaults with the top links and flavour text switched on, for tests of
/// those features (both are off by default until the client supplies them).
final DesignConfig kCanopyOnConfig = kDefaultDesignConfig.copyWith(
  toggles: kDefaultDesignConfig.toggles.copyWith(
    showFlavourText: true,
    showCanopyLinks: true,
  ),
);

/// Never reaches the network: widget tests must not.
class NoImageSearch implements ImageSearch {
  const NoImageSearch();

  @override
  Future<List<FoundImage>> search(String query, {required int count}) async =>
      const <FoundImage>[];
}
