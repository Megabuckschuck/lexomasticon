import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/core/markdown/entry_parser.dart';
import 'package:lexomasticon/core/markdown/markdown_blocks.dart';
import 'package:lexomasticon/core/markdown/section_reading.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';

Entry _entry(String body, {String id = 'epicheirema'}) => parseEntry(
  '---\ntype: lexical_seed\n---\n# $id\n\n$body',
  fileName: '$id.md',
);

Section _section(String body) => _entry('## S\n$body').sections.single;

/// The client's full sample (not bundled): numbered headings, labelled
/// lists, a plain-text trail.
final Entry _sample = parseEntry(
  File('test/fixtures/corpus/full-entry.md').readAsStringSync(),
  fileName: 'epicheirema.md',
);

void main() {
  test('roles from headings, numbered or not', () {
    expect(_sample.sections.map(roleOf).toList(), <SectionRole>[
      SectionRole.etymology,
      SectionRole.definitions,
      SectionRole.usage,
      SectionRole.translations,
      SectionRole.continuumTrail,
    ]);
    expect(roleOf(_section('x')), SectionRole.generic);
    expect(
      roleOf(_entry('## Morse Code\n...').sections.single),
      SectionRole.morse,
    );
  });

  test('a trailing note in brackets keeps the role', () {
    // Client's files (Dec): `### Global Translations (21 Languages)` showed
    // the whole list instead of the folded row.
    SectionRole role(String h) => roleOf(_entry('## $h\n...').sections.single);
    expect(
      role('Global Translations (21 Languages)'),
      SectionRole.translations,
    );
    expect(role('Morse Code (International)'), SectionRole.morse);
    expect(role('Translations (21 Languages):'), SectionRole.translations);
  });

  test('display headings drop numbering and a trailing colon', () {
    expect(
      displayHeading('2. The Four Core Definitions'),
      'The Four Core Definitions',
    );
    expect(displayHeading('Usage:'), 'Usage');
  });

  test('labelled rows: **Label:**, **Label**:, numbered, plain Label:', () {
    final rows = labelledRows(
      MarkdownBlocks.parse(
        '1. **Rhetorical / Dialectical:** A syllogism.\n'
        '* **Latin**: epichirema\n'
        '- Historical: "The orator spoke."',
      ),
    )!;
    expect(rows.map((r) => r.label), <String>[
      'Rhetorical / Dialectical',
      'Latin',
      'Historical',
    ]);
    expect(rows.map((r) => r.text), <String>[
      'A syllogism.',
      'epichirema',
      '"The orator spoke."',
    ]);
    expect(labelledRows(MarkdownBlocks.parse('* plain item')), isNull);
  });

  test('the sample has four labelled definitions and four translations', () {
    final defs = labelledRows(_sample.sections[1].blocks)!;
    expect(defs, hasLength(4));
    expect(defs.last.label, 'Lexical System Core');
    expect(
      labelledRows(_sample.sections[3].blocks)!.map((r) => r.label),
      <String>['Latin', 'French', 'German', 'Spanish'],
    );
  });

  test('link rows: bullet lists of links and separated runs of links', () {
    expect(
      linkRow(MarkdownBlocks.parse('* [[a]]\n* [[b]]'))!.map((l) => l.target),
      <String>['a', 'b'],
    );
    expect(linkRow(MarkdownBlocks.parse('[[a]], [[b]] • [[c]]'))!.length, 3);
    expect(linkRow(MarkdownBlocks.parse('* [[a]] — a gloss')), isNull);
  });

  test('level headings', () {
    expect(
      _entry(
        '## Simple Definition\nx\n\n## Advanced\ny\n\n## Definition\nz',
      ).sections.map(levelOf).toList(),
      <DefinitionLevel?>[
        DefinitionLevel.elementary,
        DefinitionLevel.advanced,
        null,
      ],
    );
  });

  test('a linked trail: links in order, the entry itself is the seed', () {
    final e = _entry(
      '## Continuum Trail\n* [[rhetoric-core]] -> [[syllogistic-matrix]] -> [[epicheirema]]',
    );
    expect(continuumTokens(e.sections.single, e).map((t) => '$t'), <String>[
      'rhetoric-core',
      'syllogistic-matrix',
      '*epicheirema*',
    ]);
  });

  test(
    'a plain ──► trail splits into tokens; (Active Seed) marks the seed',
    () {
      final tokens = continuumTokens(_sample.sections.last, _sample);
      expect(tokens.map((t) => '$t'), <String>[
        'Root Node: Logos',
        'Syllogism',
        '*Epicheirema*',
        'Fortified Proof Matrix',
      ]);
      expect(tokens[1].link.target, 'Syllogism');
    },
  );

  test('a plain trail over several lines keeps its words apart', () {
    final e = _entry('## Continuum Trail\n* Alpha → Beta\n* Gamma → Delta');
    expect(continuumTokens(e.sections.single, e).map((t) => '$t'), <String>[
      'Alpha',
      'Beta',
      'Gamma',
      'Delta',
    ]);
  });

  test('every bundled section reads without throwing', () {
    for (final f in Directory('assets/corpus').listSync().whereType<File>()) {
      final e = parseEntry(f.readAsStringSync(), fileName: f.path);
      for (final s in e.sections) {
        roleOf(s);
        labelledRows(s.blocks);
        linkRow(s.blocks);
        continuumTokens(s, e);
      }
    }
  });

  test('a file titled by `## word` reads its `###` headings as sections', () {
    final Entry e = parseEntry(
      File('test/fixtures/corpus/headed-obsidian.md').readAsStringSync(),
      fileName: 'Epicheirema.md',
    );
    expect(e.title, 'epicheirema');
    expect(e.definition, 'A reasoned argument used to support a conclusion.');
    expect(e.related, hasLength(7));
    final Map<String, Section> byHeading = <String, Section>{
      for (final s in e.sections) s.heading.toLowerCase(): s,
    };
    expect(roleOf(byHeading['definitions']!), SectionRole.definitions);
    expect(labelledRows(byHeading['definitions']!.blocks), hasLength(4));
    expect(
      roleOf(byHeading['lexomasticon continuum']!),
      SectionRole.continuumTrail,
    );
    expect(morsePairs(byHeading['morse code']!), hasLength(11));
    final List<LabelledRow> rows = dotRows(byHeading['global translations']!)!;
    expect(rows, hasLength(21));
    expect((rows.first.label, rows.first.text), ('Mandarin', '论证结构'));
  });

  test('a tiered Continuum Matrix reads as rungs, named by `word:`', () {
    final Entry e = parseEntry(
      File('test/fixtures/corpus/tiered-continuum.md').readAsStringSync(),
      fileName: 'hungry-continuum-seed.md',
    );
    expect(e.title, 'hungry');
    final Section matrix = e.sections.firstWhere(
      (s) => roleOf(s) == SectionRole.seedContinuum,
    );
    final List<ContinuumStep> steps = continuumSteps(matrix, e)!;
    expect(steps.map((s) => s.rank), <int>[1, 2, 4, 5, 7, 9, 11, 12, 14, 15]);
    expect(steps.where((s) => s.seed).map((s) => s.word), <String>['hungry']);
    expect(steps.first.note, startsWith('Very mild, transient'));
    expect(steps.where((s) => s.tier != null), hasLength(5));
    expect(steps.first.tier, startsWith('LOW TIER'));
  });

  test('the Epicheirema template keeps its tiers in one 1–15 ladder', () {
    final Entry e = parseEntry(
      File('test/fixtures/corpus/epicheirema-continuum.md').readAsStringSync(),
      fileName: 'hungry.md',
    );
    expect(e.title, 'hungry');
    final List<Section> ladders = e.sections
        .where((s) => roleOf(s) == SectionRole.seedContinuum)
        .toList();
    expect(ladders, hasLength(1));
    final List<ContinuumStep> steps = continuumSteps(ladders.single, e)!;
    expect(steps.map((s) => s.rank), <int>[1, 2, 4, 5, 7, 9, 11, 12, 14, 15]);
    expect(steps.where((s) => s.seed).map((s) => s.word), <String>['hungry']);
    expect(steps.where((s) => s.tier != null), hasLength(5));
    // The tiers left the top level; the notes after the ladder stay.
    final List<String> headings = e.sections.map((s) => s.heading).toList();
    expect(headings.where((h) => h.contains('TIER')), isEmpty);
    expect(headings, contains('ARCHITECTURAL CONTINUUM REASONING'));
    expect(headings.last, 'versioning');
  });

  test(
    'the template continuum line: (7) word is the seed, ranks not looked up',
    () {
      final Entry e = parseEntry(
        File(
          'test/fixtures/corpus/epicheirema-continuum.md',
        ).readAsStringSync(),
        fileName: 'hungry.md',
      );
      final Section line = e.sections.firstWhere(
        (s) => roleOf(s) == SectionRole.continuumTrail,
      );
      final List<TrailToken> tokens = continuumTokens(line, e);
      expect(tokens.where((t) => t.active).map((t) => t.label), <String>[
        '(7) Hungry',
      ]);
      expect(tokens.first.label, '(1) Peckish');
      expect(tokens.first.link.target, 'Peckish');
    },
  );

  test("the client's Dense Obsidian exemplar reads as dictionary sections", () {
    final Entry e = parseEntry(
      File('test/fixtures/corpus/dense-obsidian.md').readAsStringSync(),
      fileName: 'epicheirema.md',
    );
    expect(e.definition, 'A reasoned argument used to support a conclusion.');
    expect(e.related.map((l) => l.label), contains('Syllogism'));
    expect(e.related, hasLength(7));
    final Map<String, Section> byHeading = <String, Section>{
      for (final s in e.sections) s.heading: s,
    };
    expect(
      byHeading.keys,
      containsAll(<String>[
        'Etymology',
        'Definitions',
        'Usage Examples',
        'Pronunciation',
        'Lexical Family',
        'Synonyms',
        'Word-Game Metadata',
        'Morse Code',
        'Global Translations',
        'Lexomasticon Continuum',
        'Versioning',
      ]),
    );
    expect(
      labelledRows(byHeading['Definitions']!.blocks)!.map((r) => r.label),
      <String>[
        'Elementary Definition',
        'Standard Definition',
        'Advanced Definition',
        'Lexomasticon Definition',
      ],
    );
    expect(roleOf(byHeading['Usage Examples']!), SectionRole.usage);
    expect(labelledRows(byHeading['Usage Examples']!.blocks), hasLength(4));
    expect(roleOf(byHeading['Morse Code']!), SectionRole.morse);
    expect(roleOf(byHeading['Global Translations']!), SectionRole.translations);
    expect(morsePairs(byHeading['Morse Code']!)!.take(3), <(String, String)>[
      ('E', '.'),
      ('P', '.--.'),
      ('I', '..'),
    ]);
    expect(morsePairs(byHeading['Morse Code']!), hasLength(11));
    expect(
      wordLinks(byHeading['Synonyms']!.blocks)!.map((l) => l.label),
      <String>[
        'argument',
        'proposition',
        'demonstration',
        'proof',
        'syllogistic argument',
      ],
    );
    expect(
      continuumTokens(byHeading['Lexomasticon Continuum']!, e).join(' '),
      'Thought Reason Argument Structured Argument *Epicheirema* '
      'Formal Logic Persuasion',
    );
    // No markup survives as text.
    for (final s in e.sections) {
      for (final b in s.blocks) {
        expect(b.plainText, isNot(matches(RegExp(r'</?\w+>|\*'))));
      }
    }
  });

  test('callout dropdowns open sections too', () {
    final Entry e = _entry('> [!info]- Morse Code\n> - Letters: U L\n');
    expect(e.sections.single.heading, 'Morse Code');
    expect(roleOf(e.sections.single), SectionRole.morse);
  });

  test('a (n) word / ^hover / \$\$\\text{} continuum reads as rungs', () {
    final Entry e = parseEntry(
      File('test/fixtures/corpus/hover-continuum.md').readAsStringSync(),
      fileName: 'hungry-continuum-seed.md',
    );
    expect(e.title, 'hungry');
    final Section s = e.sections.firstWhere(
      (s) => roleOf(s) == SectionRole.seedContinuum,
    );
    final List<ContinuumStep> steps = continuumSteps(s, e)!;
    expect(
      steps.toString(),
      '[1 peckish, 4 sharp-set, 7 *hungry*, 14 starving]',
    );
    expect(
      steps.first.note,
      'A very mild, passing awareness of appetite; easily ignored.',
    );
    expect(steps[2].note, startsWith('The universal'));
    expect(steps.last.note, startsWith('A critical'));
  });

  test('a written Seed Continuum reads as ranked rungs, gaps kept', () {
    final Entry e = parseEntry(
      File('test/fixtures/corpus/seed-continuum.md').readAsStringSync(),
      fileName: 'ultimatum.md',
    );
    final Section s = e.sections.firstWhere(
      (s) => roleOf(s) == SectionRole.seedContinuum,
    );
    final List<ContinuumStep> steps = continuumSteps(s, e)!;
    expect(steps.map((s) => s.rank), <int>[
      1,
      2,
      3,
      5,
      6,
      7,
      9,
      10,
      11,
      12,
      13,
      15,
    ]);
    expect(steps.first.word, 'plea');
    expect(steps.first.note, startsWith('low tier: a humble'));
    expect(steps.where((s) => s.seed).map((s) => s.word), <String>[
      'ultimatum',
    ]);
    // The eager example's bold rungs read the same.
    final Entry eager = _entry(
      '## Seed Continuum\n* ** 7. eager** (baseline anchor: x)\n* ** 8. earnest** (high-middle tier: y)\n',
      id: 'eager',
    );
    expect(
      continuumSteps(eager.sections.single, eager).toString(),
      '[7 *eager*, 8 earnest]',
    );
  });

  group('continuumLine', () {
    test('plain ranked trail (Epicheirema template): rank, word, seed', () {
      final Entry e = _entry(
        '## Lexomasticon continuum\n(1) Peckish → (4) Appetitive → **(7) Hungry** → (9) Ravenous',
        id: 'hungry',
      );
      final List<ContinuumStop> stops = continuumLine(e.sections.single, e);
      expect(stops.map((s) => s.rank), <int?>[1, 4, 7, 9]);
      expect(stops.map((s) => s.link.target), <String>[
        'Peckish',
        'Appetitive',
        'Hungry',
        'Ravenous',
      ]);
      expect(stops.where((s) => s.seed).single.rank, 7);
    });

    test('linked ranked trail keeps the rank before each link', () {
      final Entry e = _entry(
        '## Lexomasticon continuum\n(1) [[peckish]] → **(7) [[hungry]]** → (12) [[famished|Famished]]',
        id: 'hungry',
      );
      final List<ContinuumStop> stops = continuumLine(e.sections.single, e);
      expect(stops.map((s) => s.rank), <int?>[1, 7, 12]);
      expect(stops.map((s) => s.label), <String>[
        'peckish',
        'hungry',
        'Famished',
      ]);
      expect(stops.map((s) => s.seed), <bool>[false, true, false]);
    });

    test(
      'bulleted 1–15 trail (G-series): one stop per bullet, seed at (7)',
      () {
        final Entry e = parseEntry(
          File('test/fixtures/corpus/g-series-gamut.md').readAsStringSync(),
          fileName: 'g-series-gamut.md',
        );
        final Section line = e.sections.firstWhere(
          (s) => roleOf(s) == SectionRole.continuumTrail,
        );
        final List<ContinuumStop> stops = continuumLine(line, e);
        expect(stops.map((s) => s.rank), <int?>[
          for (int i = 1; i <= 15; i++) i,
        ]);
        expect(stops.map((s) => s.label).take(8), <String>[
          'speck',
          'fragment',
          'sliver',
          'subset',
          'band',
          'register',
          'gamut',
          'range',
        ]);
        expect(stops.where((s) => s.seed).single.rank, 7);
        expect(
          continuumTokens(line, e).where((t) => t.active).single.label,
          'gamut',
        );
      },
    );

    test('unranked linked trail: ranks are null', () {
      final Entry e = _entry(
        '## Continuum Trail\n* [[rhetoric-core]] -> [[epicheirema]]',
      );
      expect(continuumLine(e.sections.single, e).map((s) => s.rank), <int?>[
        null,
        null,
      ]);
    });
  });
}
