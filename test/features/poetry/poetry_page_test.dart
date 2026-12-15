import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_config_cubit.dart';
import 'package:lexomasticon/core/design/design_defaults.dart';
import 'package:lexomasticon/core/design/tokens_poetry.dart';
import 'package:lexomasticon/features/corpus/corpus_cubit.dart';
import 'package:lexomasticon/features/corpus/corpus_repository.dart';
import 'package:lexomasticon/features/corpus/domain/corpus_index.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/poetry/poem_writer.dart';
import 'package:lexomasticon/features/poetry/poetry_cubit.dart';

import '../../helpers/pump_app.dart';
import 'poetry_cubit_test.dart' show ScriptedWriter, haiku, note;

final PoetryCopy copy = kDefaultDesignConfig.copy.poetry;

const String regular =
    'the tide comes in\nthe tide goes out\nthe sand stays still\nthe gulls cry out\n\n'
    'the moon looks down\nthe sea replies\nthe shore keeps time\nthe night goes by';

Future<void> openPoetry(
  WidgetTester tester, {
  PoemWriter writer = const NoPoemWriter(),
  Size size = kIpadLandscape,
  double keyboard = 0,
  CorpusRepository? corpus,
  bool loadCorpus = true,
}) async {
  await pumpLexomasticon(
    tester,
    size: size,
    keyboard: keyboard,
    poemWriter: writer,
    corpus: corpus,
    loadCorpus: loadCorpus,
  );
  await tester.ensureVisible(find.byKey(UiKeys.poetryButton));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(UiKeys.poetryButton));
  await tester.pumpAndSettle();
}

Finder fieldText(Key key) =>
    find.descendant(of: find.byKey(key), matching: find.byType(EditableText));

void main() {
  testWidgets('header, theme stops at 40 with the counter', (tester) async {
    await openPoetry(tester);
    expect(find.text(copy.header), findsOneWidget);
    await tester.enterText(find.byKey(UiKeys.poetryThemeField), 'x' * 60);
    await tester.pump();
    expect(
      tester
          .widget<EditableText>(fieldText(UiKeys.poetryThemeField))
          .controller
          .text,
      'x' * 40,
    );
    expect(find.text('[0 characters remain]'), findsOneWidget);
  });

  testWidgets('Haiku greys out the custom style', (tester) async {
    await openPoetry(tester);
    TextField custom() =>
        tester.widget<TextField>(find.byKey(UiKeys.poetryCustomStyleField));
    expect(custom().enabled, isTrue);
    await tester.tap(find.byKey(UiKeys.poetryStyle));
    await tester.pumpAndSettle();
    await tester.tap(find.text(copy.styleHaiku).last);
    await tester.pumpAndSettle();
    expect(custom().enabled, isFalse);
  });

  testWidgets('not available: note, Write disabled, Check again', (
    tester,
  ) async {
    final ScriptedWriter w = ScriptedWriter(
      <Object>[],
      available: PoemAvailability.appleIntelligenceNotEnabled,
    );
    await openPoetry(tester, writer: w);
    expect(find.text(copy.unavailableOff), findsOneWidget);
    await tester.enterText(find.byKey(UiKeys.poetryThemeField), 'tide');
    await tester.pump();
    expect(
      tester.widget<FilledButton>(find.byKey(UiKeys.poetryWrite)).onPressed,
      isNull,
    );
    w.available = PoemAvailability.available;
    await tester.ensureVisible(find.byKey(UiKeys.poetryCheckAgain));
    await tester.tap(find.byKey(UiKeys.poetryCheckAgain));
    await tester.pumpAndSettle();
    expect(find.byKey(UiKeys.poetryUnavailable), findsNothing);
    expect(
      tester.widget<FilledButton>(find.byKey(UiKeys.poetryWrite)).onPressed,
      isNotNull,
    );
  });

  testWidgets(
    'not ready: Apple status details under the note, gone when ready',
    (tester) async {
      final ScriptedWriter w = ScriptedWriter(
        <Object>[],
        available: PoemAvailability.modelNotReady,
        detailText: 'modelNotReady · iPadOS 27.2.1 · en_AU supported',
      );
      await openPoetry(tester, writer: w);
      expect(find.text(copy.unavailableNotReady), findsOneWidget);
      expect(
        find.text('modelNotReady · iPadOS 27.2.1 · en_AU supported'),
        findsOneWidget,
      );
      w.available = PoemAvailability.available;
      await tester.ensureVisible(find.byKey(UiKeys.poetryCheckAgain));
      await tester.tap(find.byKey(UiKeys.poetryCheckAgain));
      await tester.pumpAndSettle();
      expect(find.byKey(UiKeys.poetryDetails), findsNothing);
    },
  );

  testWidgets('not supported iPad shows the device note', (tester) async {
    await openPoetry(tester);
    expect(find.text(copy.unavailableDevice), findsOneWidget);
  });

  for (final Size size in <Size>[kIpadLandscape, kIpadPortrait]) {
    testWidgets('write: poem with crimson seed words and both boxes ($size)', (
      tester,
    ) async {
      final ScriptedWriter w = ScriptedWriter(<Object>[haiku, note]);
      final CorpusIndex index = CorpusIndex(<Entry>[
        ...kTestCorpus.entries,
        const Entry(id: 'tide', title: 'tide', type: 'lexical_seed'),
      ]);
      await openPoetry(
        tester,
        writer: w,
        size: size,
        corpus: FixedCorpusRepository(index),
      );
      await tester.enterText(find.byKey(UiKeys.poetrySeedField), 'tid');
      await tester.pumpAndSettle();
      await tester.tap(find.text('tide').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(UiKeys.poetryThemeField), 'the tide');
      await tester.tap(find.byKey(UiKeys.poetryStyle));
      await tester.pumpAndSettle();
      await tester.tap(find.text(copy.styleHaiku).last);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(UiKeys.poetryWrite));
      await tester.tap(find.byKey(UiKeys.poetryWrite));
      await tester.pumpAndSettle();

      expect(find.byKey(UiKeys.poetryPoem), findsOneWidget);
      expect(find.byKey(UiKeys.poetryShapeBox), findsOneWidget);
      expect(find.byKey(UiKeys.poetryNoteBox), findsOneWidget);
      expect(find.text('Lines: 3 of 3'), findsOneWidget);
      expect(find.text(note), findsOneWidget);
      final Text poem = tester.widget<Text>(find.byKey(UiKeys.poetryPoem));
      final List<InlineSpan> spans = (poem.textSpan! as TextSpan).children!;
      final Color crimson = kDefaultDesignConfig.colors.entryHeadword;
      final List<String> red = spans
          .whereType<TextSpan>()
          .where((TextSpan s) => s.style?.color == crimson)
          .map((TextSpan s) => s.text!)
          .toList();
      expect(red, <String>['tide']);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('keyboard up in portrait: no overflow', (tester) async {
    await openPoetry(tester, size: kIpadPortrait, keyboard: 400);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(UiKeys.poetryThemeField));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('picker works when opened before the library loads, incl. an '
      'added word', (tester) async {
    const Entry added = Entry(
      id: 'zzaddedword',
      title: 'zzaddedword',
      type: 'lexical_seed',
    );
    final CorpusIndex index = CorpusIndex(<Entry>[
      ...kTestCorpus.entries,
      added,
    ]);
    await openPoetry(
      tester,
      corpus: FixedCorpusRepository(index),
      loadCorpus: false,
    );
    expect(find.byKey(UiKeys.poetrySeedLoading), findsOneWidget);
    await tester
        .element(find.byKey(UiKeys.poetryPage))
        .read<CorpusCubit>()
        .load();
    await tester.pumpAndSettle();
    expect(find.byKey(UiKeys.poetrySeedLoading), findsNothing);
    await tester.enterText(find.byKey(UiKeys.poetrySeedField), 'zzadd');
    await tester.pumpAndSettle();
    expect(find.text('zzaddedword'), findsWidgets);
    await tester.enterText(find.byKey(UiKeys.poetrySeedField), 'epich');
    await tester.pumpAndSettle();
    expect(find.text('epicheirema'), findsWidgets);
  });

  testWidgets('leaving clears the form', (tester) async {
    await openPoetry(tester);
    await tester.enterText(find.byKey(UiKeys.poetryThemeField), 'tide');
    await tester.tap(find.byKey(UiKeys.sideExit));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(UiKeys.poetryButton));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<EditableText>(fieldText(UiKeys.poetryThemeField))
          .controller
          .text,
      '',
    );
    expect(
      tester
          .element(find.byKey(UiKeys.poetryPage))
          .read<PoetryCubit>()
          .state
          .request
          .theme,
      '',
    );
  });

  for (final Size size in <Size>[kIpadLandscape, kIpadPortrait]) {
    testWidgets(
      'boxes side by side in landscape, stacked in portrait ($size)',
      (tester) async {
        final ScriptedWriter w = ScriptedWriter(<Object>[haiku, note]);
        await openPoetry(tester, writer: w, size: size);
        await tester.enterText(find.byKey(UiKeys.poetryThemeField), 'the tide');
        await tester.tap(find.byKey(UiKeys.poetryStyle));
        await tester.pumpAndSettle();
        await tester.tap(find.text(copy.styleHaiku).last);
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(UiKeys.poetryWrite));
        await tester.tap(find.byKey(UiKeys.poetryWrite));
        await tester.pumpAndSettle();
        final Rect shape = tester.getRect(find.byKey(UiKeys.poetryShapeBox));
        final Rect noteBox = tester.getRect(find.byKey(UiKeys.poetryNoteBox));
        if (size == kIpadLandscape) {
          expect(noteBox.left, greaterThanOrEqualTo(shape.right));
          expect(noteBox.top, shape.top);
        } else {
          expect(noteBox.top, greaterThanOrEqualTo(shape.bottom));
          expect(noteBox.left, shape.left);
        }
      },
    );
  }

  testWidgets('any typed word is the seed; a library word keeps its family', (
    tester,
  ) async {
    await openPoetry(tester);
    await tester.enterText(find.byKey(UiKeys.poetrySeedField), 'epich');
    await tester.pumpAndSettle();
    await tester.tap(find.text('epicheirema').last);
    await tester.pumpAndSettle();
    PoetryCubit cubit() =>
        tester.element(find.byKey(UiKeys.poetryPage)).read<PoetryCubit>();
    expect(cubit().state.request.seed?.word, 'epicheirema');
    expect(cubit().state.request.seed?.related, isNotEmpty);
    // A word that is not in the library stands on its own.
    await tester.enterText(find.byKey(UiKeys.poetrySeedField), ' moon ');
    await tester.pump();
    expect(cubit().state.request.seed?.word, 'moon');
    expect(cubit().state.request.seed?.related, isEmpty);
    // Typing a library word in full, without picking it, still brings its
    // related words.
    await tester.enterText(find.byKey(UiKeys.poetrySeedField), 'Epicheirema');
    await tester.pump();
    expect(cubit().state.request.seed?.word, 'epicheirema');
    expect(cubit().state.request.seed?.related, isNotEmpty);
    await tester.enterText(find.byKey(UiKeys.poetrySeedField), '  ');
    await tester.pump();
    expect(cubit().state.request.seed, isNull);
  });

  testWidgets('everyday words fill the seed list, with their credit', (
    tester,
  ) async {
    await openPoetry(tester);
    await tester.ensureVisible(find.byKey(UiKeys.poetryWordsCredit));
    await tester.ensureVisible(find.byKey(UiKeys.poetrySeedField));
    // Loaded at start-up, so one keystroke run shows them straight away.
    await tester.enterText(find.byKey(UiKeys.poetrySeedField), 'moonl');
    await tester.pumpAndSettle();
    await tester.tap(find.text('moonlight').last);
    await tester.pumpAndSettle();
    final PoetryCubit cubit = tester
        .element(find.byKey(UiKeys.poetryPage))
        .read<PoetryCubit>();
    expect(cubit.state.request.seed?.word, 'moonlight');
  });

  testWidgets('no Recent History on Poetry Corner, so the trail cannot move', (
    tester,
  ) async {
    await openPoetry(tester);
    expect(find.byKey(UiKeys.homeAnchor), findsOneWidget);
    expect(find.byKey(UiKeys.recentWordsButton), findsNothing);
  });

  test('seed words and the Write button meet 4.5:1 contrast', () {
    double ratio(Color a, Color b) {
      final double la = a.computeLuminance();
      final double lb = b.computeLuminance();
      final double hi = la > lb ? la : lb;
      final double lo = la > lb ? lb : la;
      return (hi + 0.05) / (lo + 0.05);
    }

    final colors = kDefaultDesignConfig.colors;
    expect(
      ratio(colors.entryHeadword, colors.background),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      ratio(colors.background, colors.entryHeadword),
      greaterThanOrEqualTo(4.5),
    );
  });

  testWidgets('a Design Panel edit to copy.poetry shows on the page', (
    tester,
  ) async {
    await openPoetry(tester);
    tester
        .element(find.byKey(UiKeys.poetryPage))
        .read<DesignConfigCubit>()
        .edit(<String>['copy', 'poetry', 'writeButton'], 'Make a poem');
    await tester.pumpAndSettle();
    expect(find.text('Make a poem'), findsOneWidget);
  });

  group('layout matrix', () {
    for (final Size size in <Size>[
      kIpadPortrait,
      kIpadLandscape,
      kCompactWindow,
    ]) {
      for (final double keyboard in <double>[0, 320]) {
        testWidgets('$size, keyboard $keyboard: no overflow; theme and Write '
            'reachable above the Ground Layer', (tester) async {
          final ScriptedWriter w = ScriptedWriter(<Object>[regular, note]);
          await openPoetry(tester, writer: w, size: size, keyboard: keyboard);
          expect(tester.takeException(), isNull);
          final double ground = tester
              .getRect(find.byKey(UiKeys.groundLayer))
              .top;
          for (final Key key in <Key>[
            UiKeys.poetryThemeField,
            UiKeys.poetryWrite,
          ]) {
            await tester.ensureVisible(find.byKey(key));
            await tester.pumpAndSettle();
            expect(
              tester.getRect(find.byKey(key)).bottom,
              lessThanOrEqualTo(ground),
              reason: '$key under the Ground Layer',
            );
          }
          await tester.enterText(find.byKey(UiKeys.poetryThemeField), 'tide');
          // Let the caret scroll finish before scrolling to Write.
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.byKey(UiKeys.poetryWrite));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(UiKeys.poetryWrite));
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.byKey(UiKeys.poetryNoteBox));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  testWidgets('the app name shows in capitals above the page name', (
    tester,
  ) async {
    await openPoetry(tester);
    expect(find.text('LEXOMASTICON'), findsWidgets);
    expect(find.byKey(UiKeys.poetryAppTitle), findsOneWidget);
  });

  testWidgets('Write closes the keyboard and brings the poem into view', (
    tester,
  ) async {
    final ScriptedWriter w = ScriptedWriter(<Object>[regular, note]);
    await openPoetry(tester, writer: w, size: kIpadPortrait, keyboard: 320);
    await tester.tap(find.byKey(UiKeys.poetryThemeField));
    await tester.enterText(find.byKey(UiKeys.poetryThemeField), 'the tide');
    await tester.pumpAndSettle();
    bool typing() =>
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<EditableText>() !=
        null;
    expect(typing(), isTrue);
    await tester.ensureVisible(find.byKey(UiKeys.poetryWrite));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(UiKeys.poetryWrite));
    await tester.pumpAndSettle();
    expect(typing(), isFalse);
    final Rect poem = tester.getRect(find.byKey(UiKeys.poetryPoem));
    final Rect ground = tester.getRect(find.byKey(UiKeys.groundLayer));
    final Rect canopy = tester.getRect(find.byKey(UiKeys.canopy));
    expect(poem.top, greaterThanOrEqualTo(canopy.bottom));
    expect(poem.top, lessThan(ground.top));
  });

  testWidgets('a new poem scrolls itself into view, even the same text twice', (
    tester,
  ) async {
    final ScriptedWriter w = ScriptedWriter(<Object>[
      regular,
      note,
      regular,
      note,
    ]);
    await openPoetry(tester, writer: w, size: kIpadPortrait);
    await tester.enterText(find.byKey(UiKeys.poetryThemeField), 'the tide');
    await tester.pumpAndSettle();
    ScrollPosition position() => tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byKey(UiKeys.poetryPage),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position;
    Future<void> writeFromBottomEdge() async {
      // Write at the very bottom edge, so the poem starts off-screen.
      await tester.ensureVisible(find.byKey(UiKeys.poetryWrite));
      await tester.pumpAndSettle();
      position().jumpTo(0);
      await tester.pumpAndSettle();
      final double before = position().pixels;
      await tester.tap(find.byKey(UiKeys.poetryWrite), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(position().pixels, greaterThan(before));
      final Rect poem = tester.getRect(find.byKey(UiKeys.poetryPoem));
      expect(
        poem.top,
        lessThan(tester.getRect(find.byKey(UiKeys.groundLayer)).top),
      );
    }

    await writeFromBottomEdge();
    await writeFromBottomEdge(); // identical poem text, a new Write
  });
}
