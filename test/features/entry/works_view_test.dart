import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_defaults.dart';
import 'package:lexomasticon/core/markdown/entry_parser.dart';
import 'package:lexomasticon/features/corpus/domain/corpus_index.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';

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

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _openWorks(WidgetTester tester) =>
    _tap(tester, find.byKey(UiKeys.worksButton));

String _title(WidgetTester tester) {
  final widget = tester.widget<Text>(find.byKey(UiKeys.entryTitle));
  return widget.data ?? widget.textSpan!.toPlainText();
}

/// The text span labelled [word] inside [within].
TextSpan _span(WidgetTester tester, String word, Finder within) {
  for (final rich in tester.widgetList<RichText>(
    find.descendant(of: within, matching: find.byType(RichText)),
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

/// Calls an inline link's tap handler (hit-testing itself is Flutter's).
Future<void> _tapSpan(WidgetTester tester, String word, Finder within) async {
  (_span(tester, word, within).recognizer! as TapGestureRecognizer).onTap!();
  await tester.pumpAndSettle();
}

List<String> _headings(WidgetTester tester) => tester
    .widgetList<Text>(
      find.descendant(
        of: find.byKey(UiKeys.worksView),
        matching: find.byWidgetPredicate(
          (w) =>
              w is Text &&
              w.style?.fontSize ==
                  kDefaultDesignConfig.typography.sectionHeadingFontSize,
        ),
      ),
    )
    .map((t) => t.data!)
    .toList();

Future<List<String>> _history(WidgetTester tester) async {
  await tester.tap(find.byKey(UiKeys.recentWordsButton));
  await tester.pumpAndSettle();
  final words = tester
      .widgetList<Widget>(
        find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith('recentWord:'),
        ),
      )
      .map((w) => (w.key! as ValueKey<String>).value.split(':').last)
      .toList();
  await tester.tapAt(Offset.zero);
  await tester.pumpAndSettle();
  return words;
}

/// The real library plus the Works fixtures. The client's own `gradient`
/// makes way for the level-sections fixture of that name.
CorpusIndex _withFixtures() => CorpusIndex(<Entry>[
  for (final e in kTestCorpus.entries)
    if (e.id != 'gradient') e,
  for (final name in <String>[
    'specimen',
    'bypass-encyclopedia',
    'bypass-adage',
    'level-sections',
    'dense-obsidian',
    'seed-continuum',
    'g-series-gamut',
  ])
    parseEntry(
      File('test/fixtures/corpus/$name.md').readAsStringSync(),
      fileName: '$name.md',
    ),
]);

/// The real corpus with the old corridor-style `deception` and `coercion`
/// (the client rewrites his files, so link tests pin these snapshots).
CorpusIndex _withOldEntries() => CorpusIndex(<Entry>[
  for (final e in kTestCorpus.entries)
    if (e.id != 'deception' && e.id != 'coercion') e,
  for (final name in <String>['deception', 'coercion'])
    parseEntry(
      File('test/fixtures/corpus/$name.md').readAsStringSync(),
      fileName: '$name.md',
    ),
]);

void main() {
  testWidgets('A1: The Works replaces the Surface body with every section', (
    tester,
  ) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await _search(tester, 'epicheirema');
    expect(find.byKey(UiKeys.worksView), findsNothing);
    await _openWorks(tester);

    expect(_headings(tester), <String>[
      'etymology',
      'definitions',
      'usage examples',
      'pronunciation',
      'lexical family',
      'rhyming words',
      'synonyms',
      'antonyms',
      'homophones / homonyms',
      'human quality mapping',
      'search matches',
      'word-game metadata',
      'Morse Code',
      'Global Translations',
      'Lexomasticon continuum',
      'discovery value',
      'versioning',
    ]);
    // The header stays; the Surface's definition line and box don't repeat.
    expect(_title(tester), 'epicheirema');
    expect(find.byKey(UiKeys.entryDefinition), findsNothing);
    expect(find.byKey(UiKeys.entryRelated), findsNothing);
    // The toggle sits under the header and at the end.
    expect(find.text(_copy.entryWorksReturn), findsNWidgets(2));
    final top = tester.getRect(find.byKey(UiKeys.worksButtonTop));
    final first = tester.getRect(find.byKey(UiKeys.worksSection(0)));
    expect(top.bottom, lessThanOrEqualTo(first.top));

    await _tap(tester, find.byKey(UiKeys.worksButtonTop));
    expect(find.byKey(UiKeys.worksView), findsNothing);
    expect(find.byKey(UiKeys.entryDefinition), findsOneWidget);
    expect(find.text(_copy.entryWorksButton), findsOneWidget);
  });

  testWidgets('A2: a tapped link opens its word straight into The Works', (
    tester,
  ) async {
    await pumpLexomasticon(
      tester,
      size: kIpadPortrait,
      corpus: FixedCorpusRepository(_withOldEntries()),
    );
    await _search(tester, 'coercion');
    await _openWorks(tester);
    await _tap(tester, find.byKey(UiKeys.link('manipulation')));
    expect(_title(tester), 'manipulation');
    expect(find.byKey(UiKeys.worksView), findsOneWidget);

    // A5: < returns to coercion, still in The Works; > comes back.
    final back = tester.widget<TextButton>(find.byKey(UiKeys.navBack));
    expect(back.onPressed, isNotNull);
    expect(
      tester.widget<TextButton>(find.byKey(UiKeys.navForward)).onPressed,
      isNull,
    );
    await _tap(tester, find.byKey(UiKeys.navBack));
    expect(_title(tester), 'coercion');
    expect(find.byKey(UiKeys.worksView), findsOneWidget);
    await _tap(tester, find.byKey(UiKeys.navForward));
    expect(_title(tester), 'manipulation');

    // A6: Recent History has the tapped word as well as the searched one.
    expect(await _history(tester), <String>['manipulation', 'coercion']);
  });

  testWidgets('A3: a link with no file is dimmed; a tap only explains', (
    tester,
  ) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await _search(tester, 'lexomasticon');
    await _openWorks(tester);
    final word = find.byKey(UiKeys.link('word-engine'));
    final label = tester.widget<Text>(
      find.descendant(of: word, matching: find.byType(Text)),
    );
    expect(label.style!.color, _colors.textMuted);
    expect(
      tester.getSemantics(word),
      isSemantics(
        label: _copy.linkMissingLine('word-engine'),
        isButton: true,
        hasTapAction: true,
      ),
    );

    await _tap(tester, word);
    expect(find.text(_copy.linkUnavailableLine('word-engine')), findsOneWidget);
    expect(_title(tester), 'Lexomasticon');
    expect(
      tester.widget<TextButton>(find.byKey(UiKeys.navBack)).onPressed,
      isNull,
    );
    expect(await _history(tester), <String>['Lexomasticon']);
  });

  testWidgets('A4: the trail: own word bold crimson and inert, rest linked', (
    tester,
  ) async {
    await pumpLexomasticon(
      tester,
      size: kIpadPortrait,
      corpus: FixedCorpusRepository(_withFixtures()),
    );
    await _search(tester, 'specimen');
    await _openWorks(tester);
    final trail = find.byKey(UiKeys.continuumTrail);
    final seed = tester.widget<Text>(
      find.descendant(of: trail, matching: find.text('specimen')),
    );
    expect(seed.style!.color, _colors.entryHeadword);
    expect(
      find.descendant(of: trail, matching: find.byKey(UiKeys.link('specimen'))),
      findsNothing,
    );
    expect(
      find.descendant(of: trail, matching: find.text(_copy.trailArrow)),
      findsNWidgets(3),
    );
    final thought = tester.widget<Text>(
      find.descendant(
        of: find.byKey(UiKeys.link('thought')),
        matching: find.byType(Text),
      ),
    );
    expect(thought.style!.color, _colors.textMuted);
    await _tap(
      tester,
      find.descendant(of: trail, matching: find.byKey(UiKeys.link('lying'))),
    );
    expect(_title(tester), 'lying');
  });

  testWidgets('G-series: Surface part of speech; bulleted trail in order', (
    tester,
  ) async {
    await pumpLexomasticon(
      tester,
      size: kIpadPortrait,
      corpus: FixedCorpusRepository(_withFixtures()),
    );
    await _search(tester, 'gamut');
    expect(
      tester.widget<Text>(find.byKey(UiKeys.entryPartOfSpeech)).data,
      _copy.partOfSpeechLine('gamut', 'noun'),
    );
    await _openWorks(tester);
    final trail = find.byKey(UiKeys.continuumTrail);
    expect(
      find.descendant(of: trail, matching: find.text(_copy.trailArrow)),
      findsNWidgets(14),
    );
    final seed = tester.widget<Text>(
      find.descendant(of: trail, matching: find.text('gamut')),
    );
    expect(seed.style!.color, _colors.entryHeadword);
    for (final String w in <String>['speck', 'range', 'totality']) {
      expect(
        find.descendant(of: trail, matching: find.byKey(UiKeys.link(w))),
        findsOneWidget,
        reason: w,
      );
    }
    final double speck = tester
        .getTopLeft(find.descendant(of: trail, matching: find.text('speck')))
        .dx;
    final double range = tester
        .getTopLeft(find.descendant(of: trail, matching: find.text('range')))
        .dy;
    final double seedY = tester
        .getTopLeft(find.descendant(of: trail, matching: find.text('gamut')))
        .dy;
    // Reading order: speck first; range on the seed's line or after it.
    expect(speck, isNonNegative);
    expect(range, greaterThanOrEqualTo(seedY));
  });

  testWidgets('the Surface family box links open their word in The Works', (
    tester,
  ) async {
    await pumpLexomasticon(
      tester,
      size: kIpadPortrait,
      corpus: FixedCorpusRepository(_withOldEntries()),
    );
    await _search(tester, 'deception');
    final box = find.byKey(UiKeys.entryRelated);
    final missing = _span(tester, 'harm', box);
    expect(missing.style!.color, _colors.textMuted);
    expect(_span(tester, 'manipulation', box).style!.color, _colors.entryLink);
    await _tapSpan(tester, 'manipulation', box);
    expect(_title(tester), 'manipulation');
    expect(find.byKey(UiKeys.worksView), findsOneWidget);
  });

  testWidgets('A7: Surface-only entries: no button; a link opens the Surface', (
    tester,
  ) async {
    await pumpLexomasticon(
      tester,
      size: kIpadPortrait,
      corpus: FixedCorpusRepository(_withFixtures()),
    );
    for (final word in <String>['byzantium', 'haste']) {
      await _search(tester, word);
      expect(find.byKey(UiKeys.entryTitle), findsOneWidget, reason: word);
      expect(find.byKey(UiKeys.worksButton), findsNothing, reason: word);
      await tester.tap(find.byKey(UiKeys.homeAnchor));
      await tester.pumpAndSettle();
    }
    // From deception (in byzantium's box) back to byzantium by its link.
    await _search(tester, 'byzantium');
    await _tapSpan(tester, 'deception', find.byKey(UiKeys.entryRelated));
    expect(_title(tester), 'deception');
    expect(find.byKey(UiKeys.worksView), findsOneWidget);
  });

  testWidgets('A8: a corridor entry shows its sub-lists and links', (
    tester,
  ) async {
    await pumpLexomasticon(
      tester,
      size: kIpadPortrait,
      corpus: FixedCorpusRepository(_withOldEntries()),
    );
    await _search(tester, 'deception');
    await _openWorks(tester);
    expect(find.text('Deception Includes'), findsOneWidget);
    expect(find.text('Emotional Expressions'), findsOneWidget);
    expect(
      _span(tester, 'lying', find.byKey(UiKeys.worksView)).style!.color,
      _colors.entryLink,
    );
  });

  testWidgets('A9: matrix, usage rows and folded Morse / translations', (
    tester,
  ) async {
    await pumpLexomasticon(
      tester,
      size: kIpadPortrait,
      corpus: FixedCorpusRepository(_withFixtures()),
    );
    await _search(tester, 'specimen');
    await _openWorks(tester);
    final matrix = find.byKey(UiKeys.definitionsMatrix);
    for (final label in <String>[
      'Elementary',
      'Standard',
      'Advanced',
      'Lexomasticon',
    ]) {
      // `• Label: text` on one line, like the bold-label lists.
      expect(
        find.descendant(
          of: matrix,
          matching: find.textContaining('$label: ', findRichText: true),
        ),
        findsOneWidget,
        reason: label,
      );
    }
    expect(
      find.descendant(of: matrix, matching: find.text(_copy.entryListBullet)),
      findsNWidgets(4),
    );
    expect(
      find.textContaining('Historical: ', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('Commercial: ', findRichText: true),
      findsOneWidget,
    );

    // Folded until tapped; then all 21 translations, nothing clipped.
    expect(find.textContaining('... .--.', findRichText: true), findsNothing);
    expect(find.text('Mandarin'), findsNothing);
    await _tap(tester, find.text('Morse Code'));
    expect(find.textContaining('... .--.', findRichText: true), findsOneWidget);
    await _tap(tester, find.text('Translations'));
    expect(find.text('Mandarin'), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(
      tester.getSemantics(find.text('Translations')),
      isSemantics(isButton: true, hasExpandedState: true, isExpanded: true),
    );

    // Drought Flag on the empty Notes section.
    expect(find.byKey(UiKeys.editorialFlag), findsOneWidget);
    expect(find.text(_copy.sectionAwaitingEditorial), findsOneWidget);
  });

  testWidgets('level sections group into one matrix; an empty level is '
      'flagged', (tester) async {
    await pumpLexomasticon(
      tester,
      size: kIpadPortrait,
      corpus: FixedCorpusRepository(_withFixtures()),
    );
    await _search(tester, 'gradient');
    await _openWorks(tester);
    final matrix = find.byKey(UiKeys.definitionsMatrix);
    expect(
      find.descendant(of: matrix, matching: find.text(_copy.levelAdvanced)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: matrix, matching: find.byKey(UiKeys.editorialFlag)),
      findsOneWidget,
    );
  });

  testWidgets('a resolved link word keeps its tap action for VoiceOver', (
    tester,
  ) async {
    await pumpLexomasticon(
      tester,
      size: kIpadPortrait,
      corpus: FixedCorpusRepository(_withOldEntries()),
    );
    await _search(tester, 'coercion');
    await _openWorks(tester);
    await tester.ensureVisible(find.byKey(UiKeys.link('manipulation')));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.byKey(UiKeys.link('manipulation'))),
      isSemantics(
        label: 'manipulation',
        isLink: true,
        isButton: true,
        hasTapAction: true,
      ),
    );
  });

  testWidgets('Recent History on the word on screen shows its Surface', (
    tester,
  ) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await _search(tester, 'deception');
    await _openWorks(tester);
    await tester.tap(find.byKey(UiKeys.recentWordsButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(UiKeys.recentWord('deception')));
    await tester.pumpAndSettle();
    expect(_title(tester), 'deception');
    expect(find.byKey(UiKeys.worksView), findsNothing);
    expect(
      tester.widget<TextButton>(find.byKey(UiKeys.navBack)).onPressed,
      isNull,
    );
  });

  testWidgets('the link notice does not follow you Home', (tester) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await _search(tester, 'lexomasticon');
    await _openWorks(tester);
    await _tap(tester, find.byKey(UiKeys.link('word-engine')));
    expect(find.text(_copy.linkUnavailableLine('word-engine')), findsOneWidget);
    await tester.tap(find.byKey(UiKeys.exitButton));
    await tester.pumpAndSettle();
    expect(find.text(_copy.linkUnavailableLine('word-engine')), findsNothing);
  });

  testWidgets('Recent History from an entry page opens the Surface', (
    tester,
  ) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await _search(tester, 'liberty');
    await tester.tap(find.byKey(UiKeys.homeAnchor));
    await tester.pumpAndSettle();
    await _search(tester, 'deception');
    await _openWorks(tester);
    await tester.tap(find.byKey(UiKeys.recentWordsButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(UiKeys.recentWord('liberty')));
    await tester.pumpAndSettle();
    expect(_title(tester), 'liberty');
    expect(find.byKey(UiKeys.worksView), findsNothing);
  });

  testWidgets('the edge swipe back goes Home and keeps the trail', (
    tester,
  ) async {
    await pumpLexomasticon(
      tester,
      size: kIpadPortrait,
      corpus: FixedCorpusRepository(_withOldEntries()),
    );
    await _search(tester, 'coercion');
    await _openWorks(tester);
    await _tap(tester, find.byKey(UiKeys.link('manipulation')));
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(find.byKey(UiKeys.searchBubble), findsOneWidget);
    await _search(tester, 'liberty');
    await _tap(tester, find.byKey(UiKeys.navBack));
    expect(_title(tester), 'manipulation');
    expect(find.byKey(UiKeys.worksView), findsOneWidget);
  });

  testWidgets('A1/A11: no markdown symbols or image text in any entry', (
    tester,
  ) async {
    await pumpLexomasticon(tester, size: kIpadLandscape);
    for (final entry in kTestCorpus.entries) {
      await _search(tester, entry.title);
      for (final view in <bool>[false, true]) {
        if (view) {
          if (entry.isSurfaceOnly) {
            continue;
          }
          await _openWorks(tester);
        }
        for (final rich in tester.widgetList<RichText>(
          find.descendant(
            of: find.byKey(UiKeys.entryScroll),
            matching: find.byType(RichText),
          ),
        )) {
          final text = rich.text.toPlainText(includeSemanticsLabels: false);
          final why = '${entry.id}: $text';
          expect(text, isNot(contains('**')), reason: why);
          expect(text, isNot(contains('[[')), reason: why);
          expect(text, isNot(startsWith('#')), reason: why);
          expect(text, isNot(contains('`')), reason: why);
          expect(text, isNot(contains('[image_')), reason: why);
        }
      }
      expect(tester.takeException(), isNull, reason: entry.id);
      await tester.tap(find.byKey(UiKeys.homeAnchor));
      await tester.pumpAndSettle();
    }
  });

  testWidgets("the client's Dense Obsidian exemplar shows as dictionary "
      'sections, Morse letters over their codes', (tester) async {
    await pumpLexomasticon(
      tester,
      size: kIpadPortrait,
      corpus: FixedCorpusRepository(_withFixtures()),
    );
    await _search(tester, 'dense obsidian');
    await _openWorks(tester);
    expect(
      _headings(tester),
      containsAllInOrder(<String>[
        'Etymology',
        'Definitions',
        'Usage Examples',
        'Synonyms',
        'Morse Code',
        'Global Translations',
        'Lexomasticon Continuum',
      ]),
    );
    expect(find.byKey(UiKeys.definitionsMatrix), findsOneWidget);
    expect(find.byKey(UiKeys.continuumTrail), findsOneWidget);
    expect(find.byKey(UiKeys.link('argument')), findsOneWidget);

    final morse = find.byKey(UiKeys.morseGrid);
    expect(morse, findsNothing);
    await _tap(tester, find.text('Morse Code'));
    expect(morse, findsOneWidget);
    final p = tester.getRect(
      find.descendant(of: morse, matching: find.text('P')),
    );
    final code = tester.getRect(
      find.descendant(of: morse, matching: find.text('.--.')),
    );
    expect(code.top, greaterThanOrEqualTo(p.bottom));
    expect(code.center.dx, moreOrLessEquals(p.center.dx, epsilon: 1));
  });

  testWidgets('The Works leaves out the 1–15 continuum section', (
    tester,
  ) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await _search(tester, 'hungry');
    expect(_title(tester), 'hungry');
    await _openWorks(tester);
    // The Continuum Trail line stays; section III and its tiers go.
    expect(find.byKey(UiKeys.link('ravenous')), findsWidgets);
    expect(find.textContaining('MATRIX'), findsNothing);
    expect(find.textContaining('LOW TIER'), findsNothing);
    expect(find.textContaining('Very mild, transient'), findsNothing);
  });

  testWidgets('a prose Continuum section still shows in The Works', (
    tester,
  ) async {
    // Only a real 1–15 ladder is hidden; prose under the same heading stays.
    final prose = parseEntry(
      '---\ntitle: prosaic\ntype: lexical_seed\n---\n\n'
      '## Etymology\nFrom Latin prosa.\n\n'
      '## Continuum\nIt sits between plain and dull.\n',
      fileName: 'prosaic.md',
    );
    await pumpLexomasticon(
      tester,
      size: kIpadPortrait,
      corpus: FixedCorpusRepository(
        CorpusIndex(<Entry>[...kTestCorpus.entries, prose]),
      ),
    );
    await _search(tester, 'prosaic');
    await _openWorks(tester);
    expect(
      find.textContaining('between plain and dull', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('translations sit one language per line', (tester) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await _search(tester, 'epicheirema');
    await _openWorks(tester);
    await _tap(tester, find.text('Global Translations'));
    final rows = find.byKey(UiKeys.translationRows);
    expect(rows, findsOneWidget);
    final lang = tester.getRect(
      find.descendant(of: rows, matching: find.text('Mandarin')),
    );
    final word = tester.getRect(
      find.descendant(of: rows, matching: find.textContaining('论证结构')),
    );
    expect(word.left, greaterThan(lang.right));
    expect(word.center.dy, moreOrLessEquals(lang.center.dy, epsilon: 4));
  });

  testWidgets('a translations heading with "(21 Languages)" stays folded', (
    tester,
  ) async {
    // Client's real file (2 Dec): the list showed open, with no fold.
    final wand = parseEntry(
      File(
        'test/fixtures/corpus/translations-21-languages.md',
      ).readAsStringSync(),
      fileName: 'wand.md',
    );
    await pumpLexomasticon(
      tester,
      size: kIpadPortrait,
      corpus: FixedCorpusRepository(
        CorpusIndex(<Entry>[
          ...kTestCorpus.entries.where((e) => e.id != wand.id),
          wand,
        ]),
      ),
    );
    await _search(tester, 'wand');
    await _openWorks(tester);
    expect(find.byKey(UiKeys.translationRows), findsNothing);
    await _tap(tester, find.text('Global Translations (21 Languages)'));
    expect(find.byKey(UiKeys.translationRows), findsOneWidget);
  });

  testWidgets('Recent History rows use the row height setting', (tester) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await _search(tester, 'epicheirema');
    await _search(tester, 'liberty');
    await tester.tap(find.byKey(UiKeys.recentWordsButton));
    await tester.pumpAndSettle();
    final a = tester.getRect(find.byKey(UiKeys.recentWord('liberty')));
    final b = tester.getRect(find.byKey(UiKeys.recentWord('epicheirema')));
    expect(
      b.top - a.top,
      moreOrLessEquals(kDefaultDesignConfig.sizes.recentItemHeight, epsilon: 1),
    );
  });
}
