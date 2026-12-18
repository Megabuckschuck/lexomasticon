import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexomasticon/core/markdown/entry_parser.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/funnel/domain/library_words.dart';

Entry _e(String word, String definition) => parseEntry(
  '---\ntype: dictionary-seed\n---\n## $word\n\n'
  '### definitions\n* **Elementary Definition:** $definition\n',
  fileName: '${word.toLowerCase()}.md',
);

List<String> _rows(Iterable<Entry> entries) => libraryWordsMarkdown(
  entries,
).split('\n').where((String l) => l.startsWith('- ')).toList();

void main() {
  test('every word once, A to Z, with its whole meaning', () {
    expect(
      _rows(<Entry>[
        _e('Zoophobia', 'An abnormal fear of animals.'),
        _e('altruism', 'Selfless concern for others. Often praised.'),
        _e('bibliophile', 'A lover of books.'),
        _e('Altruism', 'A duplicate title.'),
      ]),
      <String>[
        '- altruism: Selfless concern for others. Often praised.',
        '- bibliophile: A lover of books.',
        '- Zoophobia: An abnormal fear of animals.',
      ],
    );
    expect(libraryWordsMarkdown(<Entry>[_e('a', 'b.')]), contains('1 words'));
  });

  test('an abbreviation does not cut the meaning short (gamp)', () {
    expect(
      _rows(<Entry>[
        _e('gamp', 'A word (named after Mrs. Sarah Gamp) for an umbrella.'),
      ]).single,
      endsWith('for an umbrella.'),
    );
  });

  test('a long meaning stays whole on one line', () {
    final String long = List<String>.filled(40, 'word').join(' ');
    expect(_rows(<Entry>[_e('long', long)]).single, '- long: $long');
  });

  test('levels on one line: only the Elementary one', () {
    final Entry e = parseEntry(
      '## duo\n\n### definitions\n'
      'Elementary Definition: Two people. Standard Definition: A pair.\n',
      fileName: 'duo.md',
    );
    expect(_rows(<Entry>[e]).single, '- duo: Two people.');
  });

  test('a wrapped meaning keeps its second line', () {
    for (final String bullet in <String>['', '* ']) {
      final Entry e = parseEntry(
        '## bibliophile\n\n### definitions\n'
        '${bullet}Elementary Definition: A person who\ncollects rare books.\n'
        '${bullet}Standard Definition: A collector.\n',
        fileName: 'bibliophile.md',
      );
      expect(
        _rows(<Entry>[e]).single,
        '- bibliophile: A person who collects rare books.',
      );
    }
  });

  test('a word with no definition still gets its line', () {
    final Entry bare = parseEntry('## Lone\n', fileName: 'lone.md');
    expect(bare.definition, isNull);
    expect(_rows(<Entry>[bare]), <String>['- Lone']);
  });

  test('a title with a line break stays one row', () {
    final Entry e = parseEntry(
      '---\nword: "alpha\\n- invented"\n---\n## alpha\n\n'
      '### definitions\n* **Elementary Definition:** A first letter.\n',
      fileName: 'alpha.md',
    );
    expect(_rows(<Entry>[e]), hasLength(1));
  });

  group("Gerard's real layouts (test/fixtures/corpus, 18 Dec)", () {
    String rowFor(String file) => _rows(<Entry>[
      parseEntry(
        File('test/fixtures/corpus/$file').readAsStringSync(),
        fileName: file,
      ),
    ]).single;

    test('no H2 title: the Elementary line, not the title', () {
      expect(
        rowFor('audition.md'),
        startsWith('- audition: A short performance or tryout'),
      );
    });

    test('four levels in one paragraph: only the Elementary one', () {
      final String row = rowFor('aburaage.md');
      expect(row, startsWith('- aburaage: Thin slices of Japanese tofu'));
      expect(row, isNot(contains('Standard')));
    });

    test('word_core title: its title and meaning', () {
      expect(
        rowFor('arfarfan-arf.md'),
        startsWith("- arfarfan'arf: An old Victorian slang word for a drunk"),
      );
    });

    test('background first: the meaning survives (hooliganism)', () {
      expect(rowFor('hooliganism.md'), contains('naming loud, destructive'));
    });

    test(r'escaped stars stay as written (renewal: \*néwos)', () {
      expect(rowFor('renewal.md'), isNot(contains(r'\néwos')));
    });
  });
}
