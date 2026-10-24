import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_defaults.dart';
import 'package:lexomasticon/core/markdown/entry_parser.dart';
import 'package:lexomasticon/features/corpus/domain/corpus_index.dart';

import '../../helpers/pump_app.dart';

final _copy = kDefaultDesignConfig.copy;
final _colors = kDefaultDesignConfig.colors;

Future<void> _search(WidgetTester tester, String word) async {
  await tester.enterText(
    find.byKey(UiKeys.searchField, skipOffstage: false),
    word,
  );
  await tester.testTextInput.receiveAction(TextInputAction.search);
  await tester.pumpAndSettle();
}

Future<void> _openWorks(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(UiKeys.worksButton));
  await tester.tap(find.byKey(UiKeys.worksButton));
  await tester.pumpAndSettle();
}

String _title(WidgetTester tester) {
  final widget = tester.widget<Text>(find.byKey(UiKeys.entryTitle));
  return widget.data ?? widget.textSpan!.toPlainText();
}

/// The text span holding [word] in the Works view.
TextSpan _span(WidgetTester tester, String word) {
  for (final rich in tester.widgetList<RichText>(
    find.descendant(
      of: find.byKey(UiKeys.worksView),
      matching: find.byType(RichText),
    ),
  )) {
    TextSpan? hit;
    rich.text.visitChildren((span) {
      if (span is TextSpan && span.text == word) {
        hit = span;
        return false;
      }
      return true;
    });
    if (hit != null) {
      return hit!;
    }
  }
  throw StateError('no span "$word"');
}

/// Taps the link [word] in the Works view (calls its tap handler; the
/// hit-testing itself is Flutter's).
Future<void> _tapWord(WidgetTester tester, String word) async {
  (_span(tester, word).recognizer! as TapGestureRecognizer).onTap!();
  await tester.pumpAndSettle();
}

/// The Works view's texts as shown (VoiceOver labels left out).
List<String> _worksTexts(WidgetTester tester) => tester
    .widgetList<RichText>(
      find.descendant(
        of: find.byKey(UiKeys.worksView),
        matching: find.byType(RichText),
      ),
    )
    .map((r) => r.text.toPlainText(includeSemanticsLabels: false))
    .toList();

CorpusIndex _fixture() => CorpusIndex([
  parseEntry(
    '---\ntype: encyclopedia\n---\n# Byzantium\n\n## Definition\nA city.\n',
    fileName: 'byzantium.md',
  ),
  parseEntry(
    '---\ntype: lexical_seed\ntags: [adage]\n---\n# haste\n\n## Definition\nMore haste, less speed.\n',
    fileName: 'haste.md',
  ),
  parseEntry(
    '---\ntype: lexical_seed\n---\n# signal\n\n## Definition\nA sign.\n\n'
    '## Morse Code\n... .. --. -. .- .-..\n\n## Global Translations\n* French: signal\n',
    fileName: 'signal.md',
  ),
]);

void main() {
  testWidgets('With The Works opens the whole file and closes again', (
    tester,
  ) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await _search(tester, 'epicheirema');
    expect(find.byKey(UiKeys.worksView), findsNothing);

    await _openWorks(tester);
    expect(find.byKey(UiKeys.worksView), findsOneWidget);
    expect(find.text(_copy.entryWorksReturn), findsOneWidget);
    for (final heading in <String>[
      'Etymology',
      'The Works',
      'Synonyms',
      'Continuum Trail',
    ]) {
      expect(
        find.descendant(
          of: find.byKey(UiKeys.worksView),
          matching: find.text(heading),
        ),
        findsOneWidget,
        reason: heading,
      );
    }
    expect(
      find.textContaining('From the Ancient Greek', findRichText: true),
      findsOneWidget,
    );

    await _openWorks(tester);
    expect(find.byKey(UiKeys.worksView), findsNothing);
    expect(find.text(_copy.entryWorksButton), findsOneWidget);
  });

  testWidgets('no markdown symbols in any entry with The Works open', (
    tester,
  ) async {
    await pumpLexomasticon(tester, size: kIpadLandscape);
    for (final entry in kTestCorpus.entries) {
      await _search(tester, entry.title);
      if (!entry.isSurfaceOnly) {
        await _openWorks(tester);
        for (final rich in tester.widgetList<RichText>(
          find.descendant(
            of: find.byKey(UiKeys.worksView),
            matching: find.byType(RichText),
          ),
        )) {
          final text = rich.text.toPlainText();
          expect(text, isNot(contains('**')), reason: '${entry.id}: $text');
          expect(text, isNot(contains('[[')), reason: '${entry.id}: $text');
          expect(text, isNot(startsWith('#')), reason: '${entry.id}: $text');
          expect(text, isNot(contains('`')), reason: '${entry.id}: $text');
        }
      }
      expect(tester.takeException(), isNull, reason: entry.id);
      await tester.tap(find.byKey(UiKeys.homeAnchor));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('a link to a word in the library opens it in place', (
    tester,
  ) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await _search(tester, 'deception');
    await _openWorks(tester);
    final lying = _span(tester, 'lying');
    expect(lying.style!.color, _colors.entryLink);
    expect(lying.recognizer, isNotNull);

    await _tapWord(tester, 'lying');
    expect(_title(tester), 'lying');
    // A fresh page: The Works closed, scrolled to the top.
    expect(find.byKey(UiKeys.worksView), findsNothing);
    expect(find.byKey(UiKeys.entryTitle), findsOneWidget);

    await tester.tap(find.byKey(UiKeys.navBack));
    await tester.pumpAndSettle();
    expect(_title(tester), 'deception');

    await tester.tap(find.byKey(UiKeys.recentWordsButton));
    await tester.pumpAndSettle();
    expect(find.byKey(UiKeys.recentWord('lying')), findsOneWidget);
  });

  testWidgets('a link to a word with no file is dimmed and inert', (
    tester,
  ) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await _search(tester, 'deception');
    await _openWorks(tester);
    final omission = _span(tester, 'omission');
    expect(omission.style!.color, _colors.textMuted);
    expect(omission.recognizer, isNull);
    expect(omission.semanticsLabel, _copy.linkMissingLine('omission'));
  });

  testWidgets('the Continuum Trail words are links', (tester) async {
    final index = CorpusIndex([...kTestCorpus.entries]);
    await pumpLexomasticon(
      tester,
      size: kIpadPortrait,
      corpus: FixedCorpusRepository(index),
    );
    await _search(tester, 'epicheirema');
    await _openWorks(tester);
    final trail = _span(tester, 'epicheirema');
    expect(trail.recognizer, isNotNull);
    expect(
      _worksTexts(tester),
      contains('rhetoric-core → syllogistic-matrix → epicheirema'),
    );
  });

  testWidgets('Structural Bypass: encyclopedia and adage entries have no '
      'With The Works', (tester) async {
    await pumpLexomasticon(
      tester,
      size: kIpadPortrait,
      corpus: FixedCorpusRepository(_fixture()),
    );
    for (final word in <String>['byzantium', 'haste']) {
      await _search(tester, word);
      expect(find.byKey(UiKeys.entryTitle), findsOneWidget, reason: word);
      expect(find.byKey(UiKeys.worksButton), findsNothing, reason: word);
      await tester.tap(find.byKey(UiKeys.homeAnchor));
      await tester.pumpAndSettle();
    }
    await _search(tester, 'signal');
    expect(find.byKey(UiKeys.worksButton), findsOneWidget);
  });

  testWidgets('Morse code and translations open from folded accordions', (
    tester,
  ) async {
    await pumpLexomasticon(
      tester,
      size: kIpadPortrait,
      corpus: FixedCorpusRepository(_fixture()),
    );
    await _search(tester, 'signal');
    await _openWorks(tester);
    expect(find.text('Morse Code'), findsOneWidget);
    expect(find.text('Global Translations'), findsOneWidget);
    expect(find.textContaining('... ..', findRichText: true), findsNothing);
    await tester.tap(find.text('Morse Code'));
    await tester.pumpAndSettle();
    expect(find.textContaining('... ..', findRichText: true), findsOneWidget);
    expect(find.textContaining('French', findRichText: true), findsNothing);
  });
}
