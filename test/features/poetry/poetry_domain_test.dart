import 'package:flutter_test/flutter_test.dart';
import 'package:lexomasticon/features/poetry/domain/poem_prompt.dart';
import 'package:lexomasticon/features/poetry/domain/poem_request.dart';
import 'package:lexomasticon/features/poetry/domain/poem_text.dart';
import 'package:lexomasticon/features/poetry/domain/verse_shape.dart';
import 'package:lexomasticon/features/poetry/poetry_labels.dart';
import 'package:lexomasticon/features/search/launch_page.dart';

import '../../helpers/pump_app.dart' show kTestCorpus;

const String _haiku =
    'The tide returns home\nsalt and silver on the stones\nthe moon keeps its word';
const String _regular = 'a\nb\nc\nd\n\ne\nf\ng\nh';

void main() {
  group('launch phrase', () {
    test('opens Poetry Corner in any case, with stray spaces', () {
      expect(launchPageFor('Poetry Corner'), LaunchPage.poetryCorner);
      expect(launchPageFor('  poetry   CORNER '), LaunchPage.poetryCorner);
      expect(launchPageFor('poetry partner'), LaunchPage.poetryCorner);
    });

    test('near misses stay word searches', () {
      expect(launchPageFor('poetry'), isNull);
      expect(launchPageFor('poetry corners'), isNull);
      expect(launchPageFor('corner'), isNull);
    });
  });

  group('request', () {
    test('a theme of only spaces is not ready', () {
      expect(const PoemRequest(theme: '   ').isReady, isFalse);
      expect(const PoemRequest(theme: 'tide').isReady, isTrue);
    });

    test('custom style is dropped for haiku and limerick', () {
      expect(
        const PoemRequest(
          theme: 't',
          style: PoemStyle.haiku,
          customStyle: 'Sestina',
        ).effectiveCustomStyle,
        '',
      );
      expect(
        const PoemRequest(
          theme: 't',
          customStyle: ' Sestina ',
        ).effectiveCustomStyle,
        'Sestina',
      );
    });
  });

  group('shape check', () {
    test('every style passes with its exact layout', () {
      String block(int n) =>
          List<String>.generate(n, (int i) => 'line $i').join('\n');
      expect(shapeProblem(_regular, PoemStyle.regular), isNull);
      expect(
        shapeProblem(
          '${block(4)}\n\n${block(4)}\n\n${block(4)}',
          PoemStyle.threeStanzas,
        ),
        isNull,
      );
      expect(shapeProblem(_haiku, PoemStyle.haiku), isNull);
      expect(shapeProblem(block(5), PoemStyle.limerick), isNull);
      expect(shapeProblem(block(14), PoemStyle.sonnet), isNull);
    });

    test('a 4-line haiku and a 13-line sonnet fail with the count', () {
      expect(
        shapeProblem('$_haiku\nextra', PoemStyle.haiku),
        contains('4 lines'),
      );
      final String thirteen = List<String>.filled(13, 'x').join('\n');
      expect(shapeProblem(thirteen, PoemStyle.sonnet), contains('13 lines'));
    });

    test('Regular with 8 lines but the wrong stanza break fails', () {
      expect(
        shapeProblem('a\nb\nc\n\nd\ne\nf\ng\nh', PoemStyle.regular),
        isNotNull,
      );
      expect(
        shapeProblem('a\nb\nc\nd\ne\nf\ng\nh', PoemStyle.regular),
        isNotNull,
      );
    });
  });

  group('prosody (best effort)', () {
    test('a 10-10-10 haiku and an unrhymed limerick need a repair', () {
      const String long =
          'the evening tide keeps returning to the shore\nthe silver water whispers softly in the dark\nthe gentle moon is watching over all of us';
      expect(prosodyProblem(long, PoemStyle.haiku), contains('line 1'));
      const String unrhymed =
          'a cat sat\non a mat\nby the door\nin the hall\nwith a dog';
      expect(prosodyProblem(unrhymed, PoemStyle.limerick), isNotNull);
    });

    test('punctuation-only lines are never verse', () {
      expect(shapeProblem('...\n...\n...', PoemStyle.haiku), isNotNull);
      expect(
        shapeProblem('...\n...\na dog\na log\n...', PoemStyle.limerick),
        isNotNull,
      );
      expect(rhymePattern(<String>['...', '!!!']), isNotEmpty);
      expect(
        prosodyProblem('...\n...\na dog\na log\n...', PoemStyle.limerick),
        isNotNull,
      );
    });

    test('a limerick must be AABBA: B pair rhymes and differs from A', () {
      expect(
        prosodyProblem(
          'a cat\na hat\na dog\nthe sun\na mat',
          PoemStyle.limerick,
        ),
        isNotNull,
      );
      expect(
        prosodyProblem('a cat\na hat\na mat\na bat\na rat', PoemStyle.limerick),
        isNotNull,
      );
      expect(
        prosodyProblem('a cat\na hat\na dog\na log\na mat', PoemStyle.limerick),
        isNull,
      );
    });

    test('a 5-7-5 haiku passes, including "fire"', () {
      expect(prosodyProblem(_haiku, PoemStyle.haiku), isNull);
      expect(
        prosodyProblem(
          'fire in the hearth\nthe kettle sings its old song\nwinter at the door',
          PoemStyle.haiku,
        ),
        isNull,
      );
    });

    test('a sonnet in 4/4/4/2 passes the shape check', () {
      String q(int n) => List<String>.filled(
        n,
        'I walk along the river in the light',
      ).join('\n');
      final String sonnet = '${q(4)}\n\n${q(4)}\n\n${q(4)}\n\n${q(2)}';
      expect(shapeProblem(sonnet, PoemStyle.sonnet), isNull);
      expect(prosodyProblem(sonnet, PoemStyle.sonnet), isNull);
    });
  });

  group('appraisal', () {
    test('haiku report: 3 lines, 5-7-5 estimate', () {
      final ShapeReport r = appraiseShape(_haiku, PoemStyle.haiku);
      expect(r.lines, 3);
      expect(r.linesMatch, isTrue);
      expect(r.syllables, <int>[5, 7, 5]);
    });

    test('limerick rhyme estimate AABBA', () {
      const String limerick =
          'There once was a cat in the night\nwho wanted to fly like a kite\nshe jumped from a wall\nand had a great fall\nbut landed just fine in the light';
      expect(appraiseShape(limerick, PoemStyle.limerick).rhyme, 'AABBA');
    });

    test('eye rhymes and sound rhymes use the exception table', () {
      expect(rhymeKey('my love'), isNot(rhymeKey('I move')));
      expect(rhymeKey('the moon'), rhymeKey('a tune'));
      expect(rhymeKey('in time'), rhymeKey('a rhyme'));
      expect(rhymeKey('the stone'), rhymeKey('alone'));
    });

    test('syllable estimates for known words', () {
      const Map<String, int> words = <String, int>{
        'tide': 1,
        'silver': 2,
        'returns': 2,
        'stones': 1,
        'beautiful': 3,
        'apricate': 3,
        'moon': 1,
        'little': 2,
        'wanted': 2,
        'jumped': 1,
      };
      words.forEach(
        (String w, int n) => expect(countSyllables(w), n, reason: w),
      );
    });
  });

  group('normalise', () {
    test('drops Title: lines, headings and markdown', () {
      expect(
        normalizePoem('Title: The Tide\n$_haiku', PoemStyle.haiku),
        _haiku,
      );
      expect(
        normalizePoem('# The Tide\n\n**$_haiku**', PoemStyle.haiku),
        _haiku,
      );
    });

    test('drops a one-line first block before the verse', () {
      expect(
        normalizePoem('The Tide\n\n$_regular', PoemStyle.regular),
        _regular,
      );
    });

    test('a sonnet laid out 1/4/4/5 keeps all 14 lines', () {
      const String line = 'I walk along the river in the light';
      String q(int n) => List<String>.filled(n, line).join('\n');
      final String sonnet = '${q(1)}\n\n${q(4)}\n\n${q(4)}\n\n${q(5)}';
      final String out = normalizePoem(sonnet, PoemStyle.sonnet);
      expect(shapeProblem(out, PoemStyle.sonnet), isNull);
    });

    test('keeps a first verse line that contains the theme', () {
      expect(normalizePoem(_haiku, PoemStyle.haiku), _haiku);
    });

    test('strips list markers and quotes, collapses blank lines', () {
      expect(
        normalizePoem(
          '"a\nb\nc\nd\n\n\n\n- e\n- f\n- g\n- h"',
          PoemStyle.regular,
        ),
        _regular,
      );
    });
  });

  group('note', () {
    test('needs 2 sentences, keeps at most 3', () {
      expect(normalizeNote('Lovely.'), isNull);
      expect(normalizeNote(''), isNull);
      expect(normalizeNote('One. Two!'), 'One. Two!');
      expect(normalizeNote('One. Two. Three. Four.'), 'One. Two. Three.');
    });
  });

  group('seed words', () {
    test('whole words with simple endings, case-insensitive', () {
      const String poem = 'Tides and the tide; a heart, not art. Tiding.';
      final List<(int, int)> ranges = seedWordRanges(poem, <String>[
        'tide',
        'art',
      ]);
      expect(
        ranges.map(((int, int) r) => poem.substring(r.$1, r.$2)).toList(),
        <String>['Tides', 'tide', 'art'],
      );
    });

    test("possessives count, other contractions don't", () {
      const String poem = "moonlight's gleam, the moonlight’s glow; don't";
      final List<(int, int)> ranges = seedWordRanges(poem, <String>[
        'moonlight',
        'don',
      ]);
      expect(
        ranges.map(((int, int) r) => poem.substring(r.$1, r.$2)).toList(),
        <String>["moonlight's", 'moonlight’s'],
      );
    });
  });

  group('prompt', () {
    const PoemSeed seed = PoemSeed(
      word: 'apricate',
      definition: 'To bask in the sun.',
      related: <String>['bask', 'sun'],
    );

    test('includes style rule, theme, seed and filled extras only', () {
      final PoemPrompt p = buildPoemPrompt(
        const PoemRequest(
          theme: 'winter light',
          style: PoemStyle.haiku,
          seed: seed,
          customStyle: 'Sestina',
          tones: <PoemTone>{PoemTone.calm},
        ),
      );
      expect(p.prompt, contains('exactly 3 lines'));
      expect(p.prompt, contains('winter light'));
      expect(p.prompt, contains('apricate'));
      expect(p.prompt, contains('To bask in the sun.'));
      expect(p.prompt, contains('calm'));
      expect(p.prompt, isNot(contains('Sestina')));
      expect(p.prompt, isNot(contains('Scene')));
      expect(p.instructions, contains('no title'));
    });

    test('custom style is flavour; base counts stay', () {
      final PoemPrompt p = buildPoemPrompt(
        const PoemRequest(theme: 't', customStyle: 'Sestina'),
      );
      expect(p.prompt, contains('exactly 2 stanzas of 4 lines'));
      expect(p.prompt, contains('Sestina'));
    });

    test('a very long custom style is clipped inside the prompt', () {
      final PoemPrompt p = buildPoemPrompt(
        PoemRequest(theme: 't', customStyle: 'z' * 5000),
      );
      expect(p.prompt.contains('z' * customStyleBudget), isTrue);
      expect(p.prompt.contains('z' * (customStyleBudget + 1)), isFalse);
    });

    test('minimal prompt keeps theme, style and seed word only', () {
      final PoemPrompt p = buildPoemPrompt(
        PoemRequest(
          theme: 't',
          seed: seed,
          scene: 'x' * 300,
          customStyle: 'y' * 60,
        ),
        minimal: true,
      );
      expect(p.prompt, contains('apricate'));
      expect(p.prompt, isNot(contains('xxx')));
      expect(p.prompt, isNot(contains('yyy')));
      expect(p.prompt, isNot(contains('bask in')));
    });

    test('oversized imported seed values are bounded, minimal retry too', () {
      final PoemSeed huge = PoemSeed(
        word: 'w' * 5000,
        definition: 'd' * 5000,
        related: <String>[
          for (int i = 0; i < 500; i++) '${'r' * 3000}$i',
          'bask',
          'BASK',
        ],
      );
      final PoemSeed b = huge.bounded();
      expect(b.word.length, PoemSeed.wordBudget);
      expect(b.definition.length, PoemSeed.definitionBudget);
      expect(b.related.length, lessThanOrEqualTo(PoemSeed.relatedCount));
      expect(
        b.related.fold(0, (int a, String r) => a + r.length),
        lessThanOrEqualTo(PoemSeed.relatedTotalBudget),
      );
      for (final bool minimal in <bool>[false, true]) {
        final PoemPrompt p = buildPoemPrompt(
          PoemRequest(theme: 't', seed: huge),
          minimal: minimal,
        );
        expect(p.prompt.length, lessThan(1200), reason: 'minimal: $minimal');
      }
      expect(
        huge.keywords.length,
        lessThanOrEqualTo(PoemSeed.relatedCount + 1),
      );
    });

    test('related words are de-duplicated ignoring case', () {
      const PoemSeed s = PoemSeed(
        word: 'apricate',
        related: <String>['bask', 'Bask', ' sun ', 'apricate'],
      );
      expect(s.bounded().related, <String>['bask', 'sun']);
    });

    test('sonnet prompt does not demand one block', () {
      expect(
        buildPoemPrompt(
          const PoemRequest(theme: 't', style: PoemStyle.sonnet),
        ).prompt,
        isNot(contains('one block')),
      );
    });

    test('a repair after the too-long fallback stays minimal', () {
      final PoemPrompt p = buildRepairPrompt(
        PoemRequest(theme: 't', scene: 'x' * 300),
        'You wrote 4 lines.',
        minimal: true,
      );
      expect(p.prompt, contains('You wrote 4 lines.'));
      expect(p.prompt, isNot(contains('xxx')));
    });

    test('repair prompt carries the reason', () {
      expect(
        buildRepairPrompt(
          const PoemRequest(theme: 't'),
          'You wrote 4 lines.',
        ).prompt,
        contains('You wrote 4 lines.'),
      );
    });
  });

  test('a real entry seeds the continuum words as well as related ones', () {
    final PoemSeed seed = seedFromEntry(
      kTestCorpus.find('epicheirema')!,
    ).bounded();
    expect(seed.word, 'epicheirema');
    expect(
      seed.related,
      containsAll(<String>['thought', 'reason', 'argument', 'persuasion']),
    );
    expect(seed.related, isNot(contains('epicheirema')));
    expect(seed.keywords.length, lessThanOrEqualTo(PoemSeed.relatedCount + 1));
  });
}
