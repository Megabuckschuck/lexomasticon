import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_defaults.dart';
import 'package:lexomasticon/features/recent_words/recent_words_cubit.dart';
import 'package:lexomasticon/features/recent_words/recent_words_store.dart';

import '../../helpers/pump_app.dart';

void main() {
  final start = DateTime.utc(2026, 10, 17, 9);

  group('RecentWordsCubit', () {
    test('newest first, repeats move up ignoring case, capped at 10', () {
      var now = start;
      final cubit = RecentWordsCubit(clock: () => now);
      for (var i = 0; i < 12; i++) {
        now = now.add(const Duration(minutes: 1));
        cubit.record('word$i');
      }
      expect(cubit.state, hasLength(RecentWordsCubit.maxWords));
      expect(cubit.state.first.word, 'word11');

      cubit.record('  WORD5 ');
      expect(cubit.state.first.word, 'WORD5');
      expect(
        cubit.state.where((w) => w.word.toLowerCase() == 'word5'),
        hasLength(1),
      );

      cubit.record('   ');
      expect(cubit.state.first.word, 'WORD5');
    });

    test('the cap follows the Design Panel setting (client 30 Nov)', () {
      var now = start;
      var limit = 20;
      final cubit = RecentWordsCubit(clock: () => now, limit: () => limit);
      for (var i = 0; i < 25; i++) {
        now = now.add(const Duration(minutes: 1));
        cubit.record('word$i');
      }
      expect(cubit.state, hasLength(20));

      limit = 15;
      cubit.record('word24');
      expect(cubit.state, hasLength(15));
    });

    test('a word drops off a week after it was last used', () {
      var now = start;
      final saved = <List<RecentWord>>[];
      final cubit = RecentWordsCubit(
        clock: () => now,
        save: (w) async => saved.add(w),
      );
      cubit.record('oodle');
      now = start.add(const Duration(days: 3));
      cubit.record('boatful');

      now = start.add(const Duration(days: 6, hours: 23, minutes: 59));
      cubit.refresh();
      expect(cubit.state.map((w) => w.word), <String>['boatful', 'oodle']);

      now = start.add(const Duration(days: 7));
      cubit.refresh();
      expect(cubit.state.map((w) => w.word), <String>['boatful']);
      expect(saved.last.map((w) => w.word), <String>['boatful']);
    });

    test('expired words are dropped on start-up', () {
      final cubit = RecentWordsCubit(
        initial: <RecentWord>[
          RecentWord('fresh', start),
          RecentWord('stale', start.subtract(const Duration(days: 8))),
        ],
        clock: () => start.add(const Duration(hours: 1)),
      );
      expect(cubit.state.map((w) => w.word), <String>['fresh']);
    });

    test('words over a lowered limit are saved away on start-up', () {
      final saved = <List<RecentWord>>[];
      final cubit = RecentWordsCubit(
        initial: <RecentWord>[
          for (var i = 0; i < 30; i++) RecentWord('word$i', start),
        ],
        clock: () => start.add(const Duration(hours: 1)),
        limit: () => 5,
        save: (w) async => saved.add(w),
      );
      expect(cubit.state, hasLength(5));
      expect(saved.single, hasLength(5));
    });
  });

  test('store round-trips and skips bad items', () {
    final words = <RecentWord>[RecentWord('epicheirema', start)];
    expect(RecentWordsStore.decode(RecentWordsStore.encode(words)), words);
    expect(
      RecentWordsStore.decode(
        '[{"word":"ok","at":"2026-10-17T09:00:00Z"},'
        '{"word":3},{"at":"x"},"junk"]',
      ),
      hasLength(1),
    );
    expect(RecentWordsStore.decode('{}'), isEmpty);
  });

  testWidgets('a searched word appears in the dropdown and reruns on tap', (
    tester,
  ) async {
    final copy = kDefaultDesignConfig.copy;
    await pumpLexomasticon(tester, size: kIpadLandscape);

    await tester.tap(find.byKey(UiKeys.recentWordsButton));
    await tester.pumpAndSettle();
    expect(find.text(copy.recentWordsEmpty), findsOneWidget);
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(UiKeys.searchField), 'epicheirema');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.byKey(UiKeys.entryTitle), findsOneWidget);

    // Home clears the field; the word stays in Recent Words.
    await tester.tap(find.byKey(UiKeys.homeAnchor));
    await tester.pumpAndSettle();
    expect(find.text('epicheirema'), findsNothing);

    await tester.tap(find.byKey(UiKeys.recentWordsButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(UiKeys.recentWord('epicheirema')));
    await tester.pumpAndSettle();

    // The entry opens over home; the bubble behind it holds the word.
    expect(find.byKey(UiKeys.entryTitle), findsOneWidget);
    final field = tester.widget<TextField>(
      find.byKey(UiKeys.searchField, skipOffstage: false),
    );
    expect(field.controller!.text, 'epicheirema');
  });

  testWidgets('30 words: the oldest scrolls into view and reruns, landscape', (
    tester,
  ) async {
    await pumpLexomasticon(
      tester,
      size: kIpadLandscape,
      config: kDefaultDesignConfig.copyWith(
        layout: kDefaultDesignConfig.layout.copyWith(recentWordsMax: 30),
      ),
    );
    final RecentWordsCubit cubit = tester
        .element(find.byKey(UiKeys.recentWordsButton))
        .read<RecentWordsCubit>();
    for (var i = 0; i < 30; i++) {
      cubit.record('word$i');
    }
    await tester.tap(find.byKey(UiKeys.recentWordsButton));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(UiKeys.recentWord('word29')), findsOneWidget);

    // The menu stays clear of Home.
    final Rect home = tester.getRect(find.byKey(UiKeys.homeAnchor));
    final Rect newest = tester.getRect(find.byKey(UiKeys.recentWord('word29')));
    expect(newest.overlaps(home), isFalse);

    final Finder oldest = find.byKey(UiKeys.recentWord('word0'));
    await tester.ensureVisible(oldest);
    await tester.pumpAndSettle();
    expect(tester.getRect(oldest).overlaps(home), isFalse);
    await tester.tap(oldest);
    await tester.pumpAndSettle();
    final field = tester.widget<TextField>(
      find.byKey(UiKeys.searchField, skipOffstage: false),
    );
    expect(field.controller!.text, 'word0');
  });

  testWidgets('the history button reads "Recent History" to VoiceOver', (
    tester,
  ) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    expect(
      tester.getSemantics(
        find.descendant(
          of: find.byKey(UiKeys.recentWordsButton),
          matching: find.byType(IconButton),
        ),
      ),
      isSemantics(
        tooltip: kDefaultDesignConfig.copy.recentWordsLabel,
        isButton: true,
        hasTapAction: true,
      ),
    );
  });
}
