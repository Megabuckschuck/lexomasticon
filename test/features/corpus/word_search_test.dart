import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/corpus/domain/word_search.dart';

import '../../helpers/pump_app.dart';

Entry _e(String title, {String? means}) =>
    Entry(id: title.toLowerCase(), title: title, type: 'x', definition: means);

List<String> _titles(Iterable<Entry> entries) =>
    entries.map((Entry e) => e.title).toList();

void main() {
  // aa, ab … az, ba … bz: 52 titles.
  final WordSearch letters = WordSearch(<Entry>[
    for (final String a in <String>['a', 'b'])
      for (int i = 0; i < 26; i++) _e('$a${String.fromCharCode(97 + i)}'),
  ]);

  group('closest', () {
    String at(WordSearch w, String query) => w.entries[w.closest(query)].title;

    test('every title stands A to Z, the closest among them', () {
      expect(letters.entries, hasLength(52));
      expect(letters.closest('ak'), 10);
      expect(at(letters, 'ak'), 'ak');
    });

    test(
      'a word that is not there gives the neighbour sharing more letters',
      () {
        // His example (1 Jan): "laxa" stopped at leadership.
        final WordSearch w = WordSearch(<Entry>[
          _e('labyrinth'),
          _e('lacklustre'),
          _e('law-french'),
          _e('leadership'),
        ]);
        for (final String typed in <String>['laxa', 'laxadaisical']) {
          expect(at(w, typed), 'law-french');
        }
        for (final String typed in <String>['lack', 'lackadaisical']) {
          expect(at(w, typed), 'lacklustre');
        }
        // As many on both sides: the next one.
        expect(at(w, 'laga'), 'law-french');
        expect(at(letters, 'akx'), 'ak');
      },
    );

    test('both ends of the alphabet, and no words at all', () {
      expect(letters.closest('a'), 0);
      expect(at(letters, 'zzzz'), 'bz');
      expect(WordSearch(const <Entry>[]).closest('one'), 0);
    });

    test('accents and capitals do not change the order', () {
      final WordSearch w = WordSearch(<Entry>[
        _e('Zebra'),
        _e('façade'),
        _e('Fable'),
        _e('fact'),
      ]);
      expect(_titles(w.entries), <String>['Fable', 'façade', 'fact', 'Zebra']);
      expect(w.closest('facade'), 1);
    });
  });

  group('mentioning', () {
    final WordSearch w = WordSearch(<Entry>[
      _e('adimpleate', means: 'To fill to the brim.'),
      _e('brimstone', means: 'Sulphur.'),
      _e('flood', means: 'Brimming over.'),
      _e('scrim', means: 'A thin cloth, unbrimmed.'),
    ]);

    test('whole words first, then word starts, never mid-word', () {
      expect(_titles(w.mentioning('brim', limit: 9)), <String>[
        'adimpleate',
        'flood',
      ]);
    });

    test('respects the limit; titles starting with the query stay out', () {
      expect(_titles(w.mentioning('brim', limit: 1)), <String>['adimpleate']);
      final WordSearch both = WordSearch(<Entry>[
        _e('brimstone', means: 'Brim fire.'),
        _e('flood', means: 'Over the brim.'),
      ]);
      expect(_titles(both.mentioning('brim', limit: 9)), <String>['flood']);
    });

    test('his real files: "brim" and "fill" bring up adimpleate', () {
      for (final String typed in <String>['brim', 'fill']) {
        expect(
          _titles(kTestCorpus.words.mentioning(typed, limit: 500)),
          contains('adimpleate'),
          reason: typed,
        );
      }
    });

    test('row labels are not a meaning, their values are', () {
      final Set<String> group = kTestCorpus.words
          .mentioning('group', limit: 5000)
          .map((Entry e) => e.title)
          .toSet();
      expect(group, isNot(contains('adimpleate')));
      final WordSearch w = WordSearch(<Entry>[
        Entry(
          id: 'a',
          title: 'a',
          type: 'x',
          sections: <Section>[
            Section(
              heading: 'lexical family',
              level: 3,
              rawBody: '* **Family Group:** [[flock]]\n* **Root:** a group',
            ),
          ],
        ),
      ]);
      expect(w.mentioning('flock', limit: 9), hasLength(1));
      expect(w.mentioning('group', limit: 9), hasLength(1));
      expect(w.mentioning('family', limit: 9), isEmpty);
    });

    test('labels without bold are not a meaning either', () {
      final WordSearch w = WordSearch(<Entry>[
        Entry(
          id: 'a',
          title: 'a',
          type: 'x',
          sections: <Section>[
            Section(
              heading: 'lexical family',
              level: 3,
              rawBody:
                  'Family Group: [[flock]]\n* Family Theme: herds\n'
                  'Used of sheep: a drove',
            ),
          ],
        ),
      ]);
      expect(w.mentioning('group', limit: 9), isEmpty);
      expect(w.mentioning('theme', limit: 9), isEmpty);
      for (final String word in <String>['flock', 'herds', 'sheep', 'drove']) {
        expect(w.mentioning(word, limit: 9), hasLength(1), reason: word);
      }
    });

    test('the level labels themselves are not a meaning', () {
      final int hits = kTestCorpus.words
          .mentioning('elementary', limit: 5000)
          .length;
      expect(hits, lessThan(kTestCorpus.entryCount ~/ 4));
    });
  });

  group('nearMisses', () {
    test('letters off: add, drop, change, swap', () {
      expect(lettersOff('epichirema', 'epicheirema', 2), 1);
      expect(lettersOff('recieve', 'receive', 2), 1);
      expect(lettersOff('acumen', 'acumen', 2), 0);
      expect(lettersOff('acumen', 'zephyr', 2), 3);
    });

    test('his example: Epichirema is one letter off Epicheirema only', () {
      expect(
        _titles(
          kTestCorpus.words.nearMisses('Epichirema'),
        ).map((String t) => t.toLowerCase()),
        <String>['epicheirema'],
      );
    });

    test('short words allow one letter; under four letters none', () {
      final WordSearch w = WordSearch(<Entry>[_e('acme'), _e('acne')]);
      expect(_titles(w.nearMisses('acnee')), <String>['acne']);
      expect(w.nearMisses('acn'), isEmpty);
    });
  });
}
