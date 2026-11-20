import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexomasticon/core/markdown/entry_parser.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/funnel/domain/next_words.dart';

Entry _e(String word, String body) => parseEntry(
  '---\ntype: dictionary-seed\n---\n## $word\n\n$body',
  fileName: '$word.md',
);

void main() {
  final Entry hungry = _e(
    'hungry',
    '### lexical family\n* **Related Entries**: [[Peckish]] • [[Inanition]]\n'
        '* **Family Theme**: Metabolic Deprivation\n\n'
        '### rhyming words\n* angry • belfry\n\n'
        '### synonyms\n* peckish • ravenous • sharp-set\n\n'
        '### antonyms\n* sated • full\n\n'
        '### lexomasticon continuum\n'
        '(1) Peckish → (4) Appetitive → **(7) Hungry** → (12) Famished\n',
  );

  test('synonyms, antonyms, continuum and related words without an entry', () {
    final List<String> words = nextWords(
      <Entry>[hungry],
      (k) => k == 'full',
      50,
    );
    expect(words, <String>[
      'peckish',
      'ravenous',
      'sharp-set',
      'sated',
      'Appetitive',
      'Famished',
      'Inanition',
    ]);
  });

  test('never the word itself, rhymes or theme labels; each word once', () {
    final List<String> words = nextWords(
      <Entry>[hungry, hungry],
      (_) => false,
      50,
    );
    expect(words, isNot(contains('hungry')));
    expect(words, isNot(contains('Hungry')));
    expect(words, isNot(contains('angry')));
    expect(words, isNot(contains('Metabolic Deprivation')));
    expect(words.where((w) => w.toLowerCase() == 'peckish'), hasLength(1));
  });

  test('a bulleted 1–15 continuum feeds the list, without the seed', () {
    final Entry gamut = parseEntry(
      File('test/fixtures/corpus/g-series-gamut.md').readAsStringSync(),
      fileName: 'gamut.md',
    );
    final List<String> words = nextWords(<Entry>[gamut], (_) => false, 50);
    expect(words, containsAll(<String>['speck', 'totality', 'breadth']));
    expect(words, isNot(contains('gamut')));
  });

  test('the per-run limit caps the list', () {
    expect(nextWords(<Entry>[hungry], (_) => false, 3), hasLength(3));
    expect(nextWords(<Entry>[hungry], (_) => false, 0), isEmpty);
  });

  test('the limit comes from funnel/settings.md, default 50', () {
    expect(nextListLimit('Next list limit: 120\n'), 120);
    expect(nextListLimit('# Funnel settings\n\n- next-list limit: 25\n'), 25);
    expect(nextListLimit(''), kDefaultNextListLimit);
    expect(nextListLimit('Next list limit: lots'), kDefaultNextListLimit);
    expect(kDefaultNextListLimit, 50);
  });

  test('next-words.md lists them for Copilot', () {
    expect(
      nextWordsMarkdown(<String>['peckish', 'sated']),
      contains('- peckish\n- sated\n'),
    );
  });
}
