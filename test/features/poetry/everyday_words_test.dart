import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexomasticon/features/poetry/everyday_words.dart';

import '../../../tool/everyday_words.dart' as tool;

// A few real ESDB lines (scowl-pre.txt format), one group per paragraph.
const String _sample = '''
35 [12dicts] 40 [3esl]: A Cv DV: color <n>
35 [12dicts] 40 [3esl]: B C D: colour <n>

35 [12dicts] 40 [3esl]: A Cv: gray <n>
35 [12dicts] 40 [3esl]: AV B C: grey <n>

35 [12dicts]: moon <n>: moons
60 [brif] 70 [moby]: moonbeam <n>
40 [3esl] 70 [moby]: color scheme <n>
35 AU [extra]: aftie <n>
35 US [extra]: fanny pack <n>
35 US [extra]: sophomore <n>
50 [name] 70 [moby]: Absalom <n/name?>
70 [5d+2a]: !abscind <v>
35 [12dicts]: - <v>: moons
40 [3esl] 50 [12dicts]: _~: abbr <abbr>
40 [3esl] 60 [12dicts]: shit <n> (vulgar-1): shits
40 [3esl] 60 [12dicts]: slurword <n> (offensive-1)
35 [12dicts] 40 [3esl]: A B: faggot <n>: faggots
''';

void main() {
  test('keeps common Australian headwords only', () {
    expect(tool.everydayWords(_sample), <String>[
      'aftie',
      'colour',
      'grey',
      'moon',
    ]);
  });

  test('the bundled list is built and uses Australian spelling', () {
    final List<String> words = File(
      tool.everydayWordsAsset,
    ).readAsLinesSync().where((w) => w.isNotEmpty).toList();
    expect(words.length, greaterThan(25000));
    expect(words, containsAll(<String>['moon', 'colour', 'centre', 'grey']));
    expect(words, isNot(contains('color')));
    // No slurs or swear words among the suggestions.
    for (final String w in tool.excludedWords) {
      expect(words, isNot(contains(w)));
    }
    expect(words, orderedEquals(List<String>.of(words)..sort()));
    expect(tool.everydayWordsAsset, everydayWordsAsset);
  });

  test('suggestions: library titles first, then new everyday words', () {
    expect(
      seedSuggestions(
        ' Moo',
        <String>['Moonraker', 'moon', 'tide'],
        <String>['mood', 'moon', 'moor', 'tide'],
      ),
      <String>['Moonraker', 'moon', 'mood', 'moor'],
    );
    expect(seedSuggestions('  ', <String>['moon'], <String>['moon']), isEmpty);
  });
}
