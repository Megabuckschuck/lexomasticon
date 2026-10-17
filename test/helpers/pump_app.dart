import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/app/app.dart';
import 'package:lexomasticon/core/design/design_config.dart';
import 'package:lexomasticon/core/design/design_config_cubit.dart';
import 'package:lexomasticon/core/design/design_defaults.dart';
import 'package:lexomasticon/features/entries/entry_count_repository.dart';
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

/// Pumps [LexomasticonApp] in a fake iPad view of logical [size].
///
/// Safe-area insets are 24 top / 20 bottom (logical). [keyboard] is the
/// software-keyboard height in logical pixels (0 = no keyboard).
Future<void> pumpLexomasticon(
  WidgetTester tester, {
  required Size size,
  DesignConfig? config,
  EntryCountRepository? repo,
  double keyboard = 0,
  Map<String, Object?> designEdits = const <String, Object?>{},
  DesignEditsSaver? saveDesignEdits,
  List<RecentWord> recentWords = const <RecentWord>[],
}) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = size * 2;
  tester.view.padding = const FakeViewPadding(top: 48, bottom: 40);
  tester.view.viewInsets = FakeViewPadding(bottom: keyboard * 2);
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    LexomasticonApp(
      initialConfig: config ?? kDefaultDesignConfig,
      entryCountRepository: repo ?? const PlaceholderEntryCountRepository(),
      designEdits: designEdits,
      saveDesignEdits: saveDesignEdits,
      recentWords: recentWords,
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}
