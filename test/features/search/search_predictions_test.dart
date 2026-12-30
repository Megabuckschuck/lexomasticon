import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_config.dart';
import 'package:lexomasticon/core/design/design_defaults.dart';
import 'package:lexomasticon/features/corpus/corpus_cubit.dart';
import 'package:lexomasticon/features/corpus/corpus_repository.dart';
import 'package:lexomasticon/features/corpus/domain/corpus_index.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/recent_words/recent_words_cubit.dart';
import 'package:lexomasticon/features/search/search_cubit.dart';

import '../../helpers/pump_app.dart';

void main() {
  for (final (Size size, double keyboard) in <(Size, double)>[
    (kIpadPortrait, 0),
    (kIpadPortrait, 313),
    (kIpadLandscape, 0),
    (kIpadLandscape, 398),
    (kCompactWindow, 0),
    (kCompactWindow, 300),
  ]) {
    testWidgets('the list fits at $size, keyboard $keyboard', (tester) async {
      await pumpLexomasticon(tester, size: size, keyboard: keyboard);
      final Finder field = find.byKey(UiKeys.searchField);
      await tester.tap(field);
      await tester.enterText(field, 'dec');
      await tester.pumpAndSettle();
      expect(find.byKey(UiKeys.predictions), findsNothing);

      await tester.enterText(field, 'dece');
      await tester.pumpAndSettle();
      final Rect list = tester.getRect(find.byKey(UiKeys.predictions));
      final Rect bubble = tester.getRect(find.byKey(UiKeys.searchBubble));
      expect(bubble.top, greaterThanOrEqualTo(0));
      expect(list.top, greaterThanOrEqualTo(bubble.bottom));
      expect(list.bottom, lessThanOrEqualTo(size.height - keyboard));
      expect(list.height, greaterThan(80));
      // The keyboard and the typed text survive the title leaving.
      final TextField w = tester.widget<TextField>(field);
      expect(w.focusNode!.hasFocus, isTrue);
      expect(w.controller!.text, 'dece');

      // A miss adds its message and words; the list still fits.
      await tester.enterText(field, 'subtext');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.byKey(UiKeys.suggestion('subject')), findsOneWidget);
      final Rect after = tester.getRect(find.byKey(UiKeys.predictions));
      expect(after.bottom, lessThanOrEqualTo(size.height - keyboard));
      expect(after.height, greaterThan(40));
    });
  }

  testWidgets('a tap opens the word, records it, and Home comes back clean', (
    tester,
  ) async {
    await pumpLexomasticon(tester, size: kIpadPortrait, keyboard: 313);
    final Finder field = find.byKey(UiKeys.searchField);
    await tester.tap(field);
    await tester.enterText(field, 'decepti');
    await tester.pumpAndSettle();
    final Finder word = find.byKey(UiKeys.prediction('deception'));
    // Touching the list must not close the keyboard.
    final TestGesture g = await tester.startGesture(tester.getCenter(word));
    await tester.pump();
    expect(tester.widget<TextField>(field).focusNode!.hasFocus, isTrue);
    await g.up();
    await tester.pumpAndSettle();
    expect(find.byKey(UiKeys.entryScroll), findsOneWidget);
    await tester.tap(find.byKey(UiKeys.homeAnchor));
    await tester.pumpAndSettle();
    expect(find.byKey(UiKeys.predictions), findsNothing);
    expect(tester.widget<TextField>(field).controller!.text, isEmpty);
    final List<RecentWord> recent = tester
        .element(field)
        .read<RecentWordsCubit>()
        .state;
    expect(recent.map((RecentWord w) => w.word), <String>['deception']);
  });

  testWidgets('bigger entry text makes taller rows', (tester) async {
    final DesignConfig big = kDefaultDesignConfig.copyWith(
      typography: kDefaultDesignConfig.typography.copyWith(
        entryBodyFontSize: 32,
      ),
    );
    await pumpLexomasticon(tester, size: kIpadPortrait, config: big);
    await tester.enterText(find.byKey(UiKeys.searchField), 'decepti');
    await tester.pumpAndSettle();
    final Finder row = find.byKey(UiKeys.prediction('deception'));
    final Size text = tester.getSize(
      find.descendant(of: row, matching: find.byType(Text)),
    );
    expect(tester.getSize(row).height, greaterThanOrEqualTo(text.height));
    expect(text.height, greaterThan(40));
  });

  testWidgets('the closest word is in view near Z', (tester) async {
    for (final double keyboard in <double>[0, 398]) {
      await pumpLexomasticon(tester, size: kIpadLandscape, keyboard: keyboard);
      await tester.enterText(find.byKey(UiKeys.searchField), 'zzzz');
      await tester.pumpAndSettle();
      final BuildContext context = tester.element(
        find.byKey(UiKeys.predictions),
      );
      final SearchState state = context.read<SearchCubit>().state;
      final Rect list = tester.getRect(find.byKey(UiKeys.predictions));
      final Rect row = tester.getRect(
        find.byKey(UiKeys.prediction(state.closestWords[state.closest].id)),
      );
      expect(row.bottom, lessThanOrEqualTo(list.bottom + 1));
      expect(row.top, greaterThanOrEqualTo(list.top));
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('the closest word stays in view as the keyboard opens', (
    tester,
  ) async {
    await pumpLexomasticon(tester, size: kIpadLandscape);
    await tester.enterText(find.byKey(UiKeys.searchField), 'zzzz');
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 398 * 2);
    await tester.pumpAndSettle();
    final SearchState state = tester
        .element(find.byKey(UiKeys.predictions))
        .read<SearchCubit>()
        .state;
    final Rect list = tester.getRect(find.byKey(UiKeys.predictions));
    final Rect row = tester.getRect(
      find.byKey(UiKeys.prediction(state.closestWords[state.closest].id)),
    );
    expect(row.bottom, lessThanOrEqualTo(list.bottom + 1));
  });

  testWidgets('opens 5 above the closest and scrolls to both ends', (
    tester,
  ) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await tester.enterText(find.byKey(UiKeys.searchField), 'dece');
    await tester.pumpAndSettle();
    SearchState state() => tester
        .element(find.byKey(UiKeys.predictions))
        .read<SearchCubit>()
        .state;
    final List<Entry> words = state().closestWords;
    final int closest = state().closest;
    Finder row(int i) => find.byKey(UiKeys.prediction(words[i].id));
    expect(words.length, greaterThan(4000));
    expect(row(closest - 5).hitTestable(), findsOneWidget);
    expect(row(closest).hitTestable(), findsOneWidget);
    expect(row(closest - 6).hitTestable(), findsNothing);

    final ScrollableState list = Scrollable.of(tester.element(row(closest)));
    await tester.drag(row(closest), const Offset(0, 200));
    await tester.pumpAndSettle();
    expect(row(closest - 8).hitTestable(), findsOneWidget);
    list.position.jumpTo(0);
    await tester.pumpAndSettle();
    expect(row(0).hitTestable(), findsOneWidget);
    list.position.jumpTo(list.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(row(words.length - 1).hitTestable(), findsOneWidget);

    // More letters: back to the closest one.
    await tester.enterText(find.byKey(UiKeys.searchField), 'decep');
    await tester.pumpAndSettle();
    expect(row(state().closest).hitTestable(), findsOneWidget);
  });

  for (final String typed in <String>['dece', 'zzzz']) {
    testWidgets('a new iPad text size keeps the closest word in view: $typed', (
      tester,
    ) async {
      // Short rows (Design Panel), which larger text makes taller.
      final DesignConfig short = kDefaultDesignConfig.copyWith(
        sizes: kDefaultDesignConfig.sizes.copyWith(predictionRowHeight: 28),
      );
      await pumpLexomasticon(tester, size: kIpadPortrait, config: short);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.enterText(find.byKey(UiKeys.searchField), typed);
      await tester.pumpAndSettle();
      final SearchState state = tester
          .element(find.byKey(UiKeys.predictions))
          .read<SearchCubit>()
          .state;
      final Finder row = find.byKey(
        UiKeys.prediction(state.closestWords[state.closest].id),
      );
      for (final double scale in <double>[2, 1]) {
        final double before = tester.getSize(row).height;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        await tester.pumpAndSettle();
        expect(row.hitTestable(), findsOneWidget, reason: 'scale $scale');
        expect(tester.getSize(row).height, isNot(before));
      }
    });
  }

  testWidgets('the keyboard leaves a list scrolled elsewhere alone', (
    tester,
  ) async {
    await pumpLexomasticon(tester, size: kIpadLandscape);
    await tester.enterText(find.byKey(UiKeys.searchField), 'dece');
    await tester.pumpAndSettle();
    final SearchState state = tester
        .element(find.byKey(UiKeys.predictions))
        .read<SearchCubit>()
        .state;
    final ScrollPosition list = Scrollable.of(
      tester.element(
        find.byKey(UiKeys.prediction(state.closestWords[state.closest].id)),
      ),
    ).position;
    list.jumpTo(0);
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 398 * 2);
    await tester.pumpAndSettle();
    expect(list.pixels, 0);
  });

  testWidgets('five long near misses stay reachable in a small window', (
    tester,
  ) async {
    const String stem = 'extraordinarily long imported library title number';
    await pumpLexomasticon(
      tester,
      size: kCompactWindow,
      keyboard: 300,
      corpus: FixedCorpusRepository(
        CorpusIndex(<Entry>[
          for (final String c in <String>['a', 'b', 'c', 'd', 'e'])
            Entry(id: c, title: '$stem $c', type: 'x'),
        ]),
      ),
    );
    await tester.enterText(find.byKey(UiKeys.searchField), '$stem z');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.getRect(find.byKey(UiKeys.predictions)).bottom,
      lessThanOrEqualTo(kCompactWindow.height - 300),
    );
    final Finder last = find.byKey(UiKeys.suggestion('e'));
    await tester.ensureVisible(last);
    await tester.pumpAndSettle();
    await tester.tap(last);
    await tester.pumpAndSettle();
    expect(find.byKey(UiKeys.entryScroll), findsOneWidget);
  });

  testWidgets('a reloaded library refreshes an open list', (tester) async {
    CorpusIndex withMeaning(String means) => CorpusIndex(<Entry>[
      Entry(id: 'acumen', title: 'acumen', type: 'x', definition: means),
    ]);
    final repo = _ChangingRepository(withMeaning('old'));
    await pumpLexomasticon(tester, size: kIpadPortrait, corpus: repo);
    await tester.enterText(find.byKey(UiKeys.searchField), 'acum');
    await tester.pumpAndSettle();
    final BuildContext context = tester.element(find.byKey(UiKeys.predictions));
    repo.index = withMeaning('new');
    await context.read<CorpusCubit>().reload();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(UiKeys.prediction('acumen')));
    await tester.pumpAndSettle();
    expect(find.textContaining('new', findRichText: true), findsWidgets);
    expect(find.textContaining('old', findRichText: true), findsNothing);
  });
}

class _ChangingRepository implements CorpusRepository {
  _ChangingRepository(this.index);

  CorpusIndex index;

  @override
  Future<CorpusIndex> load() async => index;
}
