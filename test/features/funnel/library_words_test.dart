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

void main() {
  test('every word once, A to Z, with its one-line meaning', () {
    final String md = libraryWordsMarkdown(<Entry>[
      _e('Zoophobia', 'An abnormal fear of animals.'),
      _e('altruism', 'Selfless concern for others. Often praised.'),
      _e('bibliophile', 'A lover of books.'),
      _e('Altruism', 'A duplicate title.'),
    ]);
    final List<String> rows = md
        .split('\n')
        .where((String l) => l.startsWith('- '))
        .toList();
    expect(rows, <String>[
      '- altruism: Selfless concern for others. Often praised.',
      '- bibliophile: A lover of books.',
      '- Zoophobia: An abnormal fear of animals.',
    ]);
    expect(md, contains('3 words'));
  });

  test('an abbreviation does not cut the meaning short (gamp, 18 Dec)', () {
    final String row = libraryWordsMarkdown(<Entry>[
      _e(
        'gamp',
        'A charming British word (named after Mrs. Sarah Gamp) for an umbrella.',
      ),
    ]).split('\n').firstWhere((String l) => l.startsWith('- gamp'));
    expect(row, endsWith('for an umbrella.'));
  });

  test('a word with no definition still gets its line', () {
    final Entry bare = parseEntry(
      '## Lone\n\nJust prose.',
      fileName: 'lone.md',
    );
    expect(libraryWordsMarkdown(<Entry>[bare]), contains('- Lone'));
  });

  test('a long meaning is cut at a word boundary', () {
    // 140th character falls inside a 10-letter word.
    final String long = List<String>.filled(16, 'abcdefghij').join(' ');
    final String row = libraryWordsMarkdown(<Entry>[
      _e('long', long),
    ]).split('\n').firstWhere((String l) => l.startsWith('- long'));
    final String kept = List<String>.filled(12, 'abcdefghij').join(' ');
    expect(row, '- long: $kept…');
  });

  test('one long unbroken token is cut at the limit', () {
    final String token = 'x' * (kLibraryMeaningMax + 20);
    final String row = libraryWordsMarkdown(<Entry>[
      _e('token', token),
    ]).split('\n').firstWhere((String l) => l.startsWith('- token'));
    expect(row, '- token: ${'x' * kLibraryMeaningMax}…');
  });

  test('a title with a line break stays one row', () {
    final Entry e = parseEntry(
      '---\nword: "alpha\\n- invented"\n---\n## alpha\n\n'
      '### definitions\n* **Elementary Definition:** A first letter.\n',
      fileName: 'alpha.md',
    );
    final List<String> rows = libraryWordsMarkdown(<Entry>[
      e,
    ]).split('\n').where((String l) => l.startsWith('- ')).toList();
    expect(rows, hasLength(1));
  });

  group('Gerard\'s real layouts (Codex review, 18 Dec)', () {
    String rowFor(String file) {
      final Entry e = parseEntry(
        File('assets/corpus/$file').readAsStringSync(),
        fileName: file,
      );
      return libraryWordsMarkdown(<Entry>[
        e,
      ]).split('\n').firstWhere((String l) => l.startsWith('- '));
    }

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

    test('word_core title: the Elementary line, not the pronunciation', () {
      expect(rowFor('arfarfan-arf.md'), isNot(contains('/')));
    });
  });
}
