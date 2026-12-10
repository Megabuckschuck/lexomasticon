import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexomasticon/core/markdown/entry_parser.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/funnel/domain/funnel_checks.dart';

/// A complete v1.4 template entry; [continuum] and [extra] vary per test.
String _entry(
  String word, {
  String? continuum,
  String extra = '',
  String related = '[[lexicon]]',
}) =>
    '---\ntype: dictionary-seed\n---\n'
    '## $word\n\n*$word (adjective)* • **6 Letters**\n\n'
    '### etymology\nFrom Old English.\n\n'
    '### definitions\n* **Elementary**: needing food.\n\n'
    '### usage examples\n* **Daily**: I am $word.\n\n'
    '### lexical family\n* **Related Entries**: $related\n\n'
    '### synonyms\n* peckish • ravenous\n\n'
    '### antonyms\n* sated • full\n\n'
    '### lexomasticon continuum\n'
    '${continuum ?? '(1) peckish → **(7) $word** → (12) famished'}\n\n'
    '$extra'
    '### versioning\n* **Lexomasticon Edition**: 1.4\n';

Entry _lib(String word) => parseEntry(_entry(word), fileName: '$word.md');

List<CheckedPiece> _check(
  Map<String, String> files, {
  List<Entry> library = const <Entry>[],
  Map<String, String> review = const <String, String>{},
}) => checkBatch(<Submission>[
  for (final MapEntry<String, String> f in files.entries)
    ...splitSubmission(f.key, f.value),
], FunnelKeys(library: library, review: review));

Set<ProblemCode> _codes(CheckedPiece p) =>
    p.problems.map((x) => x.code).toSet();

void main() {
  final List<Entry> library = <Entry>[_lib('lexicon'), _lib('famished')];

  test('a complete template entry has no problems', () {
    final CheckedPiece p = _check(<String, String>{
      'funnel/inbox/hungry.md': _entry('hungry'),
    }, library: library).single;
    expect(p.problems, isEmpty, reason: '${p.problems}');
    expect(p.blocking, isFalse);
    expect(p.destName, 'hungry.md');
  });

  test('G-series format: part of speech and bulleted seed at (7) are read', () {
    final CheckedPiece p = _check(<String, String>{
      'funnel/inbox/gamut.md': File(
        'test/fixtures/corpus/g-series-gamut.md',
      ).readAsStringSync(),
    }, library: library).single;
    expect(p.entry.partOfSpeech, 'noun');
    expect(
      _codes(p),
      isNot(
        anyOf(
          contains(ProblemCode.missingSection),
          contains(ProblemCode.seedMissing),
          contains(ProblemCode.seedNotAtSeven),
        ),
      ),
      reason: '${p.problems}',
    );
  });

  group('blocking (never approvable)', () {
    test('a mistyped or unknown type is checked as a word', () {
      final CheckedPiece p = _check(<String, String>{
        'funnel/inbox/alpha.md': _entry('alpha')
            .replaceFirst('dictionary-seed', 'dictionary-seeed')
            .replaceFirst(RegExp(r'### definitions\n[^\n]*\n'), ''),
      }, library: library).single;
      expect(_codes(p), contains(ProblemCode.missingDefinitions));
      expect(p.blocking, isTrue);
    });

    test('a typed, titled cheat sheet without definitions is blocked', () {
      final CheckedPiece p = _check(<String, String>{
        'funnel/inbox/emoji-&-symbol-alt-x-insert-sheet.md':
            '---\ntype: lexical_seed\n---\n# Emoji and Alt-X Insert Sheet\n\n'
            'Keyboard notes: Alt+X turns 2014 into an em dash.\n',
      }).single;
      expect(_codes(p), contains(ProblemCode.missingDefinitions));
      expect(p.blocking, isTrue);
    });

    test('typed junk with no title and no definitions is not an entry', () {
      final CheckedPiece p = _check(<String, String>{
        'funnel/inbox/junk.md':
            '---\ntype: lexical_seed\n---\nrandom emoji notes\n',
      }).single;
      expect(_codes(p), contains(ProblemCode.notAnEntry));
      expect(p.blocking, isTrue);
    });

    test('front matter without type: is not something the build bundles', () {
      final CheckedPiece p = _check(<String, String>{
        'funnel/inbox/notes.md':
            '---\ntitle: x\n---\n## x\n\n### definitions\nd\n',
      }).single;
      expect(_codes(p), contains(ProblemCode.notDiscoverable));
      expect(p.blocking, isTrue);
    });

    test('a denied name (template) is blocked', () {
      final CheckedPiece p = _check(<String, String>{
        'funnel/inbox/template.md': _entry('template'),
      }).single;
      expect(_codes(p), contains(ProblemCode.notDiscoverable));
    });

    test('a word already in the library is flagged but tickable', () {
      // Client 29 Nov: a re-upload is a newer version; ticking replaces it.
      final CheckedPiece p = _check(<String, String>{
        'funnel/inbox/Lexicon.md': _entry('Lexicon'),
      }, library: library).single;
      expect(_codes(p), contains(ProblemCode.duplicateOfLibrary));
      expect(p.blocking, isFalse);
    });

    test('a framework file without definitions stays approvable', () {
      final CheckedPiece p = _check(<String, String>{
        'funnel/inbox/frame.md':
            '---\ntype: system_framework\n---\n# The Frame\n\nHow the words fit.\n',
      }).single;
      expect(p.blocking, isFalse, reason: '${p.problems}');
    });

    test('a no-front-matter Dense Obsidian entry stays approvable', () {
      final CheckedPiece p = _check(<String, String>{
        'funnel/inbox/dense.md':
            '# DENSE\n\n**Etymology** From Latin.\n\n**Definitions** A test.\n',
      }).single;
      expect(p.blocking, isFalse, reason: '${p.problems}');
    });
  });

  group('warnings', () {
    test('every missing template section is named', () {
      final CheckedPiece p = _check(<String, String>{
        'funnel/inbox/bare.md':
            '---\ntype: dictionary-seed\n---\n## bare\n\n### definitions\nd\n',
      }).single;
      final FunnelProblem missing = p.problems.firstWhere(
        (x) => x.code == ProblemCode.missingSection,
      );
      for (final String name in <String>[
        'part of speech',
        'etymology',
        'usage examples',
        'lexical family',
        'synonyms',
        'antonyms',
        'lexomasticon continuum',
        'versioning',
      ]) {
        expect(missing.detail, contains(name));
      }
      expect(p.blocking, isFalse);
    });

    test('heading variants count (Usage Contexts, Continuum Trail)', () {
      final String src = _entry('hungry')
          .replaceFirst('### usage examples', '### Usage Contexts')
          .replaceFirst('### lexomasticon continuum', '### Continuum Trail');
      final CheckedPiece p = _check(<String, String>{
        'funnel/inbox/hungry.md': src,
      }, library: library).single;
      expect(_codes(p), isNot(contains(ProblemCode.missingSection)));
    });

    test('the seed must sit at (7)', () {
      final CheckedPiece p = _check(<String, String>{
        'funnel/inbox/hungry.md': _entry(
          'hungry',
          continuum: '(1) peckish → **(5) hungry** → (12) famished',
        ),
      }, library: library).single;
      expect(_codes(p), contains(ProblemCode.seedNotAtSeven));
    });

    test('the seed must be in the continuum line', () {
      final CheckedPiece p = _check(<String, String>{
        'funnel/inbox/hungry.md': _entry(
          'hungry',
          continuum: '(1) peckish → (7) empty → (12) famished',
        ),
      }, library: library).single;
      expect(_codes(p), contains(ProblemCode.seedMissing));
    });

    test(
      'links to words with no entry are listed (library, review, batch count)',
      () {
        final CheckedPiece p = _check(
          <String, String>{
            'funnel/inbox/hungry.md': _entry(
              'hungry',
              related: '[[lexicon]] • [[queued]] • [[thirsty]] • [[nowhere]]',
            ),
            'funnel/inbox/thirsty.md': _entry('thirsty'),
          },
          library: library,
          review: <String, String>{'queued': 'r1'},
        ).first;
        final FunnelProblem red = p.problems.firstWhere(
          (x) => x.code == ProblemCode.linkWithoutEntry,
        );
        expect(red.detail, 'nowhere');
      },
    );

    test('American spellings are flagged with the British form', () {
      final CheckedPiece p = _check(<String, String>{
        'funnel/inbox/hungry.md': _entry(
          'hungry',
          extra:
              '### discovery value\nIts color and flavor organize the page.\n\n',
        ),
      }, library: library).single;
      final FunnelProblem us = p.problems.firstWhere(
        (x) => x.code == ProblemCode.americanSpelling,
      );
      expect(us.detail, contains('color → colour'));
      expect(us.detail, contains('flavor → flavour'));
      expect(us.detail, contains('organize → organise'));
      expect(p.blocking, isFalse);
    });

    test('words cut after versioning are named', () {
      // Client 26 Nov: the AI's code box ended after 2 of 19 words; the rest
      // came as plain text after the 2nd word's versioning and were cut.
      const String rest =
          'Use code with caution.\n\nandouille\n\nnoun · /x/ · 9 letters\n\n'
          'etymology\n\nFrom French.\n\ndefinitions\n\n1. A sausage.\n\n'
          'kvell\n\nverb · /x/\n\netymology\n\nFrom Yiddish.\n';
      final CheckedPiece p = _check(<String, String>{
        'funnel/inbox/hungry.md': '${_entry('hungry')}\n$rest',
      }, library: library).single;
      final FunnelProblem cut = p.problems.singleWhere(
        (x) => x.code == ProblemCode.wordsCutAfterVersioning,
      );
      expect(cut.detail, 'andouille, kvell');
      // A comma in a cut title must not count as a second word.
      expect(cutEntryTitles('bread, butter\npos\netymology\n'), <String>[
        'bread butter',
      ]);
      expect(_codes(p), isNot(contains(ProblemCode.trimmedAfterVersioning)));
      expect(p.blocking, isFalse);
      expect(p.text, isNot(contains('andouille')));
    });

    test('chatter after versioning is trimmed and reported', () {
      final CheckedPiece p = _check(<String, String>{
        'funnel/inbox/hungry.md': '${_entry('hungry')}\nWant the next one?\n',
      }, library: library).single;
      expect(_codes(p), contains(ProblemCode.trimmedAfterVersioning));
      expect(p.text, isNot(contains('Want the next one?')));
    });
  });

  group('duplicates and identity', () {
    test('a word already on review is flagged, not blocked', () {
      final CheckedPiece p = _check(
        <String, String>{'funnel/inbox/hungry.md': _entry('hungry')},
        library: library,
        review: <String, String>{'hungry': 'rabc'},
      ).single;
      final FunnelProblem dup = p.problems.firstWhere(
        (x) => x.code == ProblemCode.alreadyOnReview,
      );
      expect(dup.detail, 'rabc');
      expect(p.blocking, isFalse);
    });

    test('the same word twice in one batch: the second is flagged', () {
      final List<CheckedPiece> ps = _check(<String, String>{
        'funnel/inbox/a/hungry.md': _entry('hungry'),
        'funnel/inbox/b/Hungry .md': _entry('Hungry '),
      }, library: library);
      expect(ps, hasLength(2));
      expect(_codes(ps.first), isNot(contains(ProblemCode.duplicateInBatch)));
      expect(_codes(ps.last), contains(ProblemCode.duplicateInBatch));
    });

    test('a bulk file becomes one piece per word, named by its title', () {
      final List<CheckedPiece> ps = _check(<String, String>{
        'funnel/inbox/batch.md': '${_entry('alpha')}\n\n${_entry('beta')}',
      }, library: library);
      expect(ps.map((p) => p.destName), <String>['alpha.md', 'beta.md']);
      expect(ps.map((p) => p.submission.piece), <int>[0, 1]);
    });

    test('a title that would escape the folder is blocked', () {
      final CheckedPiece p = _check(<String, String>{
        'funnel/inbox/x.md': '${_entry('../../README')}\n\n${_entry('beta')}',
      }).first;
      expect(p.blocking, isTrue);
      expect(p.destName, isNot(contains('/')));
    });
  });

  group('capitals (client 16 Nov: only names keep a capital)', () {
    String? capitals(CheckedPiece p) => p.problems
        .where((x) => x.code == ProblemCode.capitalNotName)
        .map((x) => x.detail)
        .firstOrNull;

    test('capitalised family links and continuum words are listed once', () {
      final CheckedPiece p = _check(<String, String>{
        'funnel/inbox/hungry.md': _entry(
          'hungry',
          related: '[[Peckish]] • [[lexicon]] • [[famished|Famished]]',
          continuum:
              '(1) Peckish → (4) Appetitive → **(7) hungry** → (12) famished',
        ),
      }, library: library).single;
      expect(capitals(p), 'Peckish, Famished, Appetitive');
    });

    test('lowercase words and Title Case Family Theme are fine', () {
      final CheckedPiece p = _check(<String, String>{
        'funnel/inbox/hungry.md': _entry(
          'hungry',
          related: '[[lexicon]]\n* **Family Theme**: Metabolic Deprivation',
        ),
      }, library: library).single;
      expect(capitals(p), isNull);
    });

    test('proper nouns in the library or the batch keep their capital', () {
      final Entry everest = parseEntry(
        '---\ntype: dictionary-seed\nis_proper_noun: true\n---\n## Everest\n',
        fileName: 'everest.md',
      );
      final List<CheckedPiece> ps = _check(
        <String, String>{
          'funnel/inbox/hungry.md': _entry(
            'hungry',
            related: '[[Everest]] • [[Olympus]] • [[lexicon]]',
          ),
          'funnel/inbox/olympus.md':
              '---\ntype: dictionary-seed\nis_proper_noun: true\n---\n'
              '## Olympus\n\n### definitions\n* A mountain.\n',
        },
        library: <Entry>[...library, everest],
      );
      expect(capitals(ps.first), isNull);
    });

    test('names without an entry come from the settings list', () {
      final CheckedPiece p = checkBatch(
        splitSubmission(
          'funnel/inbox/hungry.md',
          _entry('hungry', related: '[[Gambrinus]] • [[Guido]] • [[lexicon]]'),
        ),
        FunnelKeys(library: library, names: <String>['Gambrinus']),
      ).single;
      expect(capitals(p), 'Guido');
    });

    test('settings: "Names:" line, comma separated', () {
      expect(
        namesFromSettings(
          'Next list limit: 50\nNames: Gambrinus, Guido of Arezzo\n',
        ),
        <String>['Gambrinus', 'Guido of Arezzo'],
      );
      expect(namesFromSettings('Next list limit: 50\n'), isEmpty);
    });
  });

  group('Copilot words copied one per grey box (client 9 Dec)', () {
    const String boxed =
        '```\nkoinonia\n\nnoun · /ipa/ · 8 letters · Continuum Seed\n\n'
        'etymology\n\nFrom Greek.\n\ndefinitions\n\n'
        'Elementary Definition: fellowship.\n\nusage examples\n\n'
        'Historical Usage: a koinonia.\n\nlexomasticon continuum\n\n'
        '(1) [[atomisation]]\n(7) koinonia\n(8) [[fellowship]]\n\n'
        'versioning\n\nLexomasticon Edition: 1.4\n```\n\n---\n\n'
        '```\npropinquous\n\nadjective (kinship) · /ipa/ · Continuum Seed\n\n'
        '### etymology\nFrom Latin.\n\n### definitions\n'
        '* **Elementary Definition:** near.\n\n'
        '### lexomasticon continuum\n(1) [[topology]]\n'
        '(7) **propinquous**\n(8) [[propinquity]]\n\n'
        '### versioning\n* **Lexomasticon Edition:** 1.4\n```\n';

    test('one entry per box, titled, with part of speech and seed', () {
      final List<Submission> subs = splitSubmission('funnel/inbox/b.md', boxed);
      expect(subs, hasLength(2));
      final List<Entry> entries = <Entry>[
        for (final s in subs) parseEntry(s.text, fileName: 'x.md'),
      ];
      expect(entries.map((e) => e.title), <String>['koinonia', 'propinquous']);
      expect(entries.map((e) => e.partOfSpeech), <String>['noun', 'adjective']);
      for (final Entry e in entries) {
        expect(seedProblems(e), isEmpty, reason: e.title);
      }
      expect(subs.first.text, isNot(contains('```')));
      expect(subs.last.text, contains('(kinship) · /ipa/'));
    });

    test('other files are left exactly as they are', () {
      const String plain = '## word\n\nnoun · x\n\n### etymology\nOld.\n';
      expect(unboxCopilot(plain), plain);
      const String code = '## word\n\n```\nnot a title\n```\n';
      expect(unboxCopilot(code), code);
    });
  });

  test('the no-tick setting reads yes only', () {
    expect(autoAddFromSettings('Add new words without a tick: yes'), isTrue);
    expect(autoAddFromSettings('add new words without a tick:  YES\n'), isTrue);
    expect(autoAddFromSettings('Add new words without a tick: no'), isFalse);
    expect(autoAddFromSettings(''), isFalse);
  });
}
