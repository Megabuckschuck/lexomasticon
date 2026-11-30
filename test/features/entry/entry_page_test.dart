import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_defaults.dart';
import 'package:lexomasticon/core/markdown/entry_parser.dart';
import 'package:lexomasticon/features/corpus/domain/corpus_index.dart';
import 'package:lexomasticon/features/recent_words/recent_words_cubit.dart';

import '../../helpers/pump_app.dart';

final _copy = kDefaultDesignConfig.copy;

Future<void> _search(WidgetTester tester, String word) async {
  await tester.enterText(
    find.byKey(UiKeys.searchField, skipOffstage: false),
    word,
  );
  await tester.testTextInput.receiveAction(TextInputAction.search);
  await tester.pumpAndSettle();
}

String _textOf(WidgetTester tester, Key key) {
  final widget = tester.widget<Text>(find.byKey(key));
  return widget.data ?? widget.textSpan!.toPlainText();
}

/// Every piece of text on screen.
Iterable<String> _allText(WidgetTester tester) => tester
    .widgetList<RichText>(find.byType(RichText))
    .map((r) => r.text.toPlainText());

Future<void> _openRecent(WidgetTester tester, String word) async {
  await tester.tap(find.byKey(UiKeys.recentWordsButton));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(UiKeys.recentWord(word)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('epicheirema opens a clean Surface page', (tester) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await _search(tester, 'epicheirema');

    expect(find.byKey(UiKeys.searchBubble), findsNothing);
    expect(_textOf(tester, UiKeys.entryTitle), 'epicheirema');
    expect(_textOf(tester, UiKeys.entryPartOfSpeech), 'epicheirema (noun)');
    expect(
      _textOf(tester, UiKeys.entryDefinition),
      'epicheirema — A reasoned argument used to support a conclusion.',
    );
    expect(find.textContaining('Elementary Definition'), findsNothing);
    // The word opens the body, in the crimson accent.
    final span =
        tester.widget<Text>(find.byKey(UiKeys.entryDefinition)).textSpan!
            as TextSpan;
    final body = span.children!.first as TextSpan;
    expect(body.text, 'epicheirema');
    expect(body.style!.color, kDefaultDesignConfig.colors.entryHeadword);
    expect(
      body.style!.fontWeight,
      kDefaultDesignConfig.typography.entryHeadwordFontWeight,
    );
    expect(
      tester
          .widget<Text>(
            find.descendant(
              of: find.byKey(UiKeys.entryRelated),
              matching: find.byType(Text),
            ),
          )
          .textSpan!
          .toPlainText(includeSemanticsLabels: false),
      // Lower case since his 30 Nov edit.
      'Related Entries: enthymeme • syllogism • dialectic • ratiocination • '
      'sophism • logomachy • epicheirema',
    );
    expect(find.text(_copy.entryWorksButton), findsOneWidget);
    for (final text in _allText(tester)) {
      expect(text, isNot(contains('*')), reason: text);
      expect(text, isNot(contains('[[')), reason: text);
      expect(text, isNot(contains('#')), reason: text);
      expect(text, isNot(contains('`')), reason: text);
    }
    // Home, history and the counter stay on the entry page.
    expect(find.byKey(UiKeys.homeAnchor), findsOneWidget);
    expect(find.byKey(UiKeys.recentWordsButton), findsOneWidget);
    expect(find.text('${kTestCorpus.entryCount} entries'), findsOneWidget);
  });

  testWidgets('the title is a header; With The Works is a button', (
    tester,
  ) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await _search(tester, 'epicheirema');
    expect(
      tester.getSemantics(find.byKey(UiKeys.entryTitle)),
      isSemantics(label: 'epicheirema', isHeader: true),
    );
    expect(
      tester.getSemantics(find.byKey(UiKeys.worksButton)),
      isSemantics(
        label: _copy.entryWorksButton,
        isButton: true,
        hasTapAction: true,
      ),
    );
  });

  testWidgets('any case finds the same entry', (tester) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await _search(tester, 'Epicheirema');
    expect(_textOf(tester, UiKeys.entryTitle), 'epicheirema');
  });

  testWidgets('every bundled entry opens its Surface page', (tester) async {
    await pumpLexomasticon(tester, size: kIpadLandscape);
    for (final entry in kTestCorpus.entries) {
      await _search(tester, entry.title);
      expect(_textOf(tester, UiKeys.entryTitle), entry.displayTitle);
      expect(tester.takeException(), isNull, reason: entry.id);
      await tester.tap(find.byKey(UiKeys.homeAnchor));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('a miss says so; a partial word offers suggestions', (
    tester,
  ) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await _search(tester, 'xyz');
    expect(find.text(_copy.notFoundLine('xyz')), findsOneWidget);
    expect(find.byKey(UiKeys.entryTitle), findsNothing);

    await _search(tester, 'epi');
    expect(find.text(_copy.notFoundLine('epi')), findsOneWidget);
    await tester.tap(find.byKey(UiKeys.suggestion('epicheirema')));
    await tester.pumpAndSettle();
    expect(_textOf(tester, UiKeys.entryTitle), 'epicheirema');
  });

  testWidgets('a miss is not added to Recent Words', (tester) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await _search(tester, 'xyz');
    await tester.tap(find.byKey(UiKeys.recentWordsButton));
    await tester.pumpAndSettle();
    expect(find.text(_copy.recentWordsEmpty), findsOneWidget);
  });

  testWidgets('Home from an entry page returns to an empty hub', (
    tester,
  ) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await _search(tester, 'deception');
    await tester.tap(find.byKey(UiKeys.homeAnchor));
    await tester.pumpAndSettle();
    expect(find.byKey(UiKeys.entryTitle), findsNothing);
    final field = tester.widget<TextField>(find.byKey(UiKeys.searchField));
    expect(field.controller!.text, isEmpty);
  });

  testWidgets('Recent Words opens entries from home and from an entry page', (
    tester,
  ) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await _search(tester, 'epicheirema');
    await tester.tap(find.byKey(UiKeys.homeAnchor));
    await tester.pumpAndSettle();

    await _openRecent(tester, 'epicheirema');
    expect(_textOf(tester, UiKeys.entryTitle), 'epicheirema');

    await tester.tap(find.byKey(UiKeys.homeAnchor));
    await tester.pumpAndSettle();
    await _search(tester, 'deception');
    await _openRecent(tester, 'epicheirema');
    expect(_textOf(tester, UiKeys.entryTitle), 'epicheirema');
    // Replaced, not stacked: one entry page, and back leads home.
    expect(find.byKey(UiKeys.entryTitle, skipOffstage: false), findsOneWidget);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pop();
    await tester.pumpAndSettle();
    expect(find.byKey(UiKeys.searchBubble), findsOneWidget);
  });

  testWidgets('Case Flattening: lowercase unless a proper noun', (
    tester,
  ) async {
    final index = CorpusIndex([
      parseEntry(
        '---\ntype: lexical_seed\nis_proper_noun: false\n---\n# Epicheirema\n',
        fileName: 'epicheirema.md',
      ),
      parseEntry(
        '---\ntype: encyclopedia\nis_proper_noun: true\n---\n# Byzantium\n',
        fileName: 'byzantium.md',
      ),
    ]);
    await pumpLexomasticon(
      tester,
      size: kIpadPortrait,
      corpus: FixedCorpusRepository(index),
    );
    await _search(tester, 'epicheirema');
    expect(_textOf(tester, UiKeys.entryTitle), 'epicheirema');
    // Drought Flag: the headword over the Editorial Flag and placeholder.
    expect(_textOf(tester, UiKeys.entryDefinition), 'epicheirema');
    expect(find.byKey(UiKeys.editorialFlag), findsOneWidget);
    expect(find.text(_copy.editorialFlagLabel), findsOneWidget);
    expect(find.text(_copy.entryDefinitionMissing), findsOneWidget);
    await tester.tap(find.byKey(UiKeys.homeAnchor));
    await tester.pumpAndSettle();
    await _search(tester, 'byzantium');
    expect(_textOf(tester, UiKeys.entryTitle), 'Byzantium');
    expect(find.byKey(UiKeys.entryRelated), findsNothing);
  });

  testWidgets('Lexomasticon is always capitalised', (tester) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await _search(tester, 'LEXOMASTICON');
    expect(_textOf(tester, UiKeys.entryTitle), 'Lexomasticon');
    for (final text in _allText(tester)) {
      expect(text, isNot(contains('lexomasticon')), reason: text);
    }
    await tester.tap(find.byKey(UiKeys.recentWordsButton));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(UiKeys.recentWord('Lexomasticon')),
        matching: find.text('Lexomasticon'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the search field and a miss show Lexomasticon too', (
    tester,
  ) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await _search(tester, 'lexomasticon engine');
    expect(
      find.text(_copy.notFoundLine('Lexomasticon engine')),
      findsOneWidget,
    );
    final field = tester.widget<TextField>(find.byKey(UiKeys.searchField));
    expect(field.controller!.text, 'Lexomasticon engine');
  });

  testWidgets('a word saved in lowercase earlier shows as Lexomasticon', (
    tester,
  ) async {
    await pumpLexomasticon(
      tester,
      size: kIpadPortrait,
      recentWords: <RecentWord>[RecentWord('lexomasticon', DateTime.now())],
    );
    await tester.tap(find.byKey(UiKeys.recentWordsButton));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(UiKeys.recentWord('lexomasticon')),
        matching: find.text('Lexomasticon'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the X exits an entry page; home has no X', (tester) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    expect(find.byKey(UiKeys.exitButton), findsNothing);
    await _search(tester, 'deception');
    expect(find.byKey(UiKeys.exitButton), findsOneWidget);
    expect(
      tester.getSemantics(find.byKey(UiKeys.exitButton)),
      isSemantics(label: _copy.exitSemanticsLabel, isButton: true),
    );
    await tester.tap(find.byKey(UiKeys.exitButton));
    await tester.pumpAndSettle();
    expect(find.byKey(UiKeys.entryTitle), findsNothing);
    expect(find.byKey(UiKeys.searchBubble), findsOneWidget);
    final field = tester.widget<TextField>(find.byKey(UiKeys.searchField));
    expect(field.controller!.text, isEmpty);
  });

  testWidgets('the searched word sits at the top, even on a short entry', (
    tester,
  ) async {
    final short = CorpusIndex([
      parseEntry(
        '---\ntype: lexical_seed\n---\n# brief\n\n## Definition\nShort.\n',
        fileName: 'brief.md',
      ),
    ]);
    for (final size in <Size>[kIpadPortrait, kIpadLandscape]) {
      await pumpLexomasticon(
        tester,
        size: size,
        corpus: FixedCorpusRepository(short),
      );
      await _search(tester, 'brief');
      final canopy = tester.getRect(find.byKey(UiKeys.canopy));
      final title = tester.getRect(find.byKey(UiKeys.entryTitle));
      expect(
        title.top - canopy.bottom,
        lessThanOrEqualTo(kDefaultDesignConfig.spacing.entryTop + 1),
        reason: '$size: $title under $canopy',
      );
    }
  });

  testWidgets('the X stays clear of a long title', (tester) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await _search(tester, 'behavioural-continuum-map-1-to-15');
    final x = tester.getRect(find.byKey(UiKeys.exitButton));
    final title = tester.getRect(find.byKey(UiKeys.entryTitle));
    expect(x.overlaps(title), isFalse, reason: '$x vs $title');
  });

  testWidgets('after a miss the keyboard stays up to fix the word', (
    tester,
  ) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await tester.showKeyboard(find.byKey(UiKeys.searchField));
    await _search(tester, 'xyz');
    final field = tester.widget<TextField>(find.byKey(UiKeys.searchField));
    expect(field.focusNode!.hasFocus, isTrue);
  });

  testWidgets('the Recent Words menu has a heading above the words', (
    tester,
  ) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await _search(tester, 'epicheirema');
    await tester.tap(find.byKey(UiKeys.recentWordsButton));
    await tester.pumpAndSettle();
    final heading = tester.getRect(find.text(_copy.recentWordsLabel));
    final word = tester.getRect(find.byKey(UiKeys.recentWord('epicheirema')));
    expect(heading.bottom, lessThanOrEqualTo(word.top));
  });

  testWidgets('the Recent Words menu opens above, clear of Home', (
    tester,
  ) async {
    for (final size in <Size>[kIpadPortrait, kIpadLandscape]) {
      await pumpLexomasticon(tester, size: size);
      await _search(tester, 'epicheirema');
      await tester.tap(find.byKey(UiKeys.exitButton));
      await tester.pumpAndSettle();
      await _search(tester, 'deception');
      await tester.tap(find.byKey(UiKeys.recentWordsButton));
      await tester.pumpAndSettle();
      final home = tester.getRect(find.byKey(UiKeys.homeAnchor));
      final button = tester.getRect(find.byKey(UiKeys.recentWordsButton));
      for (final finder in <Finder>[
        find.text(_copy.recentWordsLabel),
        find.byKey(UiKeys.recentWord('epicheirema')),
        find.byKey(UiKeys.recentWord('deception')),
      ]) {
        final r = tester.getRect(finder);
        expect(r.overlaps(home), isFalse, reason: '$size $r vs Home $home');
        expect(r.bottom, lessThanOrEqualTo(button.top), reason: '$size');
      }
    }
  });

  testWidgets('placeholder links and flavour text are off by default', (
    tester,
  ) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    expect(find.byKey(UiKeys.flavourText), findsNothing);
    expect(find.text('Link 1'), findsNothing);
  });

  testWidgets('a library that fails to load says so', (tester) async {
    await pumpLexomasticon(
      tester,
      size: kIpadPortrait,
      corpus: const FixedCorpusRepository(null),
    );
    expect(find.text(_copy.searchLibraryUnavailable), findsOneWidget);
    await _search(tester, 'epicheirema');
    expect(find.byKey(UiKeys.entryTitle), findsNothing);
    expect(find.text(_copy.entryCounterPlaceholder), findsOneWidget);
  });
}
