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
    final String long = List<String>.filled(40, 'word').join(' ');
    final String row = libraryWordsMarkdown(<Entry>[
      _e('long', long),
    ]).split('\n').firstWhere((String l) => l.startsWith('- long'));
    expect(row.length, lessThanOrEqualTo(kLibraryMeaningMax + 10));
    expect(row, endsWith('…'));
  });
}
