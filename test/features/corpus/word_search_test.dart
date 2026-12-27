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
    test('3 before, the closest, then the rest: 20 in a row', () {
      final ClosestWords r = letters.closest('ak', before: 3, count: 20);
      expect(r.words, hasLength(20));
      expect(_titles(r.words).take(5), <String>['ah', 'ai', 'aj', 'ak', 'al']);
      expect(r.words[r.closest].title, 'ak');
    });

    test('a word that is not there lands between its neighbours', () {
      final ClosestWords r = letters.closest('akx', before: 3, count: 20);
      expect(r.words[r.closest].title, 'al');
      expect(r.words[r.closest - 1].title, 'ak');
    });

    test('stays full at both ends of the alphabet', () {
      final ClosestWords first = letters.closest('a', before: 3, count: 20);
      expect(first.words, hasLength(20));
      expect(first.closest, 0);
      final ClosestWords last = letters.closest('zzzz', before: 3, count: 20);
      expect(last.words, hasLength(20));
      expect(last.words[last.closest].title, 'bz');
    });

    test('fewer words than asked for: all of them; none: empty', () {
      final WordSearch two = WordSearch(<Entry>[_e('one'), _e('two')]);
      expect(two.closest('one', before: 3, count: 20).words, hasLength(2));
      final WordSearch none = WordSearch(const <Entry>[]);
      expect(none.closest('one', before: 3, count: 20).words, isEmpty);
    });

    test('accents and capitals do not change the order', () {
      final WordSearch w = WordSearch(<Entry>[
        _e('Zebra'),
        _e('façade'),
        _e('Fable'),
        _e('fact'),
      ]);
      final ClosestWords r = w.closest('facade', before: 1, count: 3);
      expect(_titles(r.words), <String>['Fable', 'façade', 'fact']);
      expect(r.closest, 1);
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

    test('respects the limit and what is already listed', () {
      expect(_titles(w.mentioning('brim', limit: 1)), <String>['adimpleate']);
      expect(
        _titles(
          w.mentioning('brim', limit: 9, except: <Entry>[_e('adimpleate')]),
        ),
        <String>['flood'],
      );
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
        const Entry(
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
        const Entry(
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
