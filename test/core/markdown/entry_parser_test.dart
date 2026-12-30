import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexomasticon/core/markdown/entry_parser.dart';
import 'package:lexomasticon/core/markdown/markdown_text.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';

Entry _fixture(String name) => parseEntry(
  File('test/fixtures/corpus/$name').readAsStringSync(),
  fileName: name,
);

List<ParseWarningKind> _kinds(Entry e) =>
    e.warnings.map((w) => w.kind).toList();

void main() {
  test('a sole ## above ### sections is the title despite a typo', () {
    final e = parseEntry(
      'markdown\n## aspersion\n### definitions\n'
      '1. Elementary Definition: An unfair remark.\n'
      '### lexical family\n* **Related Entries**: [[Slur]] • [[Libel]]\n'
      '<details>\n<summary><strong>Morse Code</strong></summary>\n'
      '.- ...\n</details>\n',
      fileName: 'aspersions.md',
    );
    expect(e.title, 'aspersion');
    expect(_kinds(e), isNot(contains(ParseWarningKind.missingDefinition)));
    expect(e.definition, 'An unfair remark.');
    expect(e.related, hasLength(2));
  });

  test('a ## title that matches the front-matter word, not the id', () {
    final e = parseEntry(
      '---\ntype: dictionary-seed\nword_core: arfarfanarf\n---\n'
      "## ARFARFAN'ARF\n*arfarfan'arf (noun/phrase)*\n"
      '### definitions\n1. Elementary Definition: A drinker.\n'
      '### lexical family\n* **Related Entries**: [[Slang]] • [[Idiom]]\n',
      fileName: 'arfarfan-arf.md',
    );
    // The heading keeps its spelling when the front-matter word only drops
    // the apostrophe.
    expect(e.title, "ARFARFAN'ARF");
    expect(e.partOfSpeech, 'noun/phrase');
    expect(_kinds(e), isNot(contains(ParseWarningKind.missingDefinition)));
    expect(e.definition, 'A drinker.');
    expect(e.related, hasLength(2));
  });

  test('every bundled corpus file parses with a title and a type', () {
    final files = Directory('assets/corpus')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.md'))
        .toList();
    expect(files, isNotEmpty);
    for (final f in files) {
      final e = parseEntry(f.readAsStringSync(), fileName: f.path);
      expect(e.title, isNotEmpty, reason: f.path);
      expect(e.type, isNotEmpty, reason: f.path);
      expect(_kinds(e), isNot(contains(ParseWarningKind.parseError)));
    }
  });

  test('a short note above the front matter is ignored', () {
    final e = parseEntry(
      'The Pristine Code Structure: infinity.md\n\nmarkdown\n'
      '---\ntype: lexical_seed\npart_of_speech: noun\n---\n# infinity\n',
      fileName: 'infinity.md',
    );
    expect(e.type, 'lexical_seed');
    expect(e.partOfSpeech, 'noun');
    expect(e.title, 'infinity');
    // A heading above a later `---` is content, not a note.
    final h = parseEntry('# heading\n---\ntype: x\n---\n', fileName: 'h.md');
    expect(h.type, isNot('x'));
  });

  test(
    'no Definition section: the heading gloss, else the first paragraph',
    () {
      final framework = parseEntry(
        '---\ntype: system_framework\n---\n'
        '# stress-suite — the diagnostic validation framework\n\n'
        '## Purpose\nIt exposes weaknesses.\n',
        fileName: 'stress-suite.md',
      );
      expect(framework.title, 'stress-suite');
      expect(framework.definition, 'the diagnostic validation framework');
      expect(_kinds(framework), contains(ParseWarningKind.missingDefinition));
      final collection = parseEntry(
        '---\ntype: vocabulary_collection\n---\n'
        '## 1. Chambers\nWords about knowing.\n',
        fileName: 'simple-layer-tier.md',
      );
      expect(collection.definition, 'Words about knowing.');
    },
  );

  test('a dash after the word in the heading is a gloss, not the title', () {
    final e = parseEntry(
      '---\ntype: lexical_seed\n---\n'
      "# abuse — the repeated violation of another's dignity\n\n"
      '## Definition\nAbuse is deliberate harm.\n',
      fileName: 'abuse.md',
    );
    expect(e.title, 'abuse');
    expect(e.definition, 'Abuse is deliberate harm.');
    expect(
      parseEntry(
        '---\ntype: lexical_seed\n---\n# half-truths\n',
        fileName: 'half-truths.md',
      ).title,
      'half-truths',
    );
  });

  test('epicheirema: title, part of speech, definition, related', () {
    final e = _fixture('epicheirema.md');
    expect(e.id, 'epicheirema');
    expect(e.title, 'epicheirema');
    expect(e.type, 'lexical_seed');
    expect(e.partOfSpeech, 'noun');
    expect(e.definition, startsWith('A sophisticated form of syllogism'));
    expect(e.related.map((l) => l.label), <String>[
      'dialectic',
      'syllogism',
      'prosyllogism',
      'aristotle',
    ]);
    expect(e.tags, <String>['logic', 'rhetoric', 'argumentation']);
    expect(e.isSurfaceOnly, isFalse);
    expect(e.sections.map((s) => s.heading), contains('Continuum Trail'));
  });

  test('deception: first paragraph only, Crosslinks, mid-body rule', () {
    final e = _fixture('deception.md');
    expect(e.definition, startsWith('Deception is the intentional act'));
    expect(e.definition, endsWith('maintenance of false belief.'));
    expect(e.definition, contains(' — '));
    expect(e.related, hasLength(7));
    expect(e.related.first.target, 'manipulation');
    // The `---` rule doesn't end the file: the last section is still read.
    expect(e.sections.last.heading, 'Architectural Conclusion');
    final silhouette = e.sections.firstWhere(
      (s) => s.heading == 'Semantic Silhouette',
    );
    expect(silhouette.subsections.map((s) => s.heading), <String>[
      'Deception Includes',
      'Deception Excludes',
    ]);
    expect(e.extra['corridor'], 'shadow-corridor');
    expect(e.extra['lexeme_number'], 59);
  });

  test('acumen: the first list item, number stripped', () {
    final e = _fixture('acumen.md');
    expect(e.definition, 'Sharpness and accuracy in making decisions.');
  });

  test('k-g-mountains is a proper noun and keeps its casing', () {
    final e = _fixture('k-g-mountains.md');
    expect(e.isProperNoun, isTrue);
    expect(e.displayTitle, e.title);
  });

  test('stray first and last lines are removed and warned about', () {
    final e = _fixture('epicheirema.md');
    expect(
      _kinds(e),
      containsAll(<ParseWarningKind>[
        ParseWarningKind.strayLeadingLine,
        ParseWarningKind.strayTrailingLine,
      ]),
    );
    expect(e.sections.last.rawBody, isNot(contains('caution')));

    final clean = parseEntry(
      '---\ntype: phrase\n---\n# Carpe diem\n\n## Meaning\nSeize the day.\n',
      fileName: 'carpe-diem.md',
    );
    expect(clean.warnings, isEmpty);
    expect(clean.definition, 'Seize the day.');
    expect(clean.isSurfaceOnly, isTrue);
  });

  test('broken input gives warnings, never exceptions', () {
    final yaml = parseEntry(
      '---\ntype: [unclosed\n---\n# word\n',
      fileName: 'w.md',
    );
    expect(_kinds(yaml), contains(ParseWarningKind.invalidFrontMatter));
    expect(yaml.type, 'lexical_seed');
    expect(yaml.title, 'word');

    final noFront = parseEntry('# word\n\nSome text.', fileName: 'w.md');
    expect(
      _kinds(noFront),
      containsAll(<ParseWarningKind>[
        ParseWarningKind.missingFrontMatter,
        ParseWarningKind.missingType,
      ]),
    );

    final noTitle = parseEntry(
      '---\ntype: lexical_seed\n---\n## Definition\nX.',
      fileName: 'two-words.md',
    );
    expect(noTitle.title, 'two words');
    expect(_kinds(noTitle), contains(ParseWarningKind.missingTitle));

    final empty = parseEntry('', fileName: 'empty.md');
    expect(empty.title, 'empty');
    expect(_kinds(empty), contains(ParseWarningKind.missingDefinition));

    final legacy = _fixture('test-file-01.md');
    expect(legacy.title, isNotEmpty);
  });

  test('inline markdown is stripped; arrows and dashes are kept', () {
    expect(
      MarkdownText.toPlain(
        '* **bold** *em* `code` [t](u) [[a|b]] [[c#h]] <b>x</b> -> y — z',
      ),
      'bold em code t b c x -> y — z',
    );
    expect(MarkdownText.toPlain('1. First item'), 'First item');
  });

  test('a stray closing ** (benford’s-law.md) never reaches the screen', () {
    expect(
      MarkdownText.toPlain('made-up numbers!** (*probability*).'),
      'made-up numbers! (probability).',
    );
    // A literal ** between two characters (code, maths) is kept.
    expect(MarkdownText.toPlain('`2**3`'), '2**3');
  });

  test('tags lose a leading #; "true" counts as a proper noun', () {
    final e = parseEntry(
      '---\ntype: Encyclopedia\ntags: "#Geo, #adage"\n'
      'is_proper_noun: "true"\n---\n# Byzantium\n',
      fileName: 'Byzantium.md',
    );
    expect(e.id, 'byzantium');
    expect(e.type, 'encyclopedia');
    expect(e.tags, <String>['geo', 'adage']);
    expect(e.isProperNoun, isTrue);
    expect(e.displayTitle, 'Byzantium');
  });

  test('Case Flattening lowercases a title unless it is a proper noun', () {
    final e = parseEntry(
      '---\ntype: lexical_seed\nis_proper_noun: false\n---\n# Epicheirema\n',
      fileName: 'epicheirema.md',
    );
    expect(e.title, 'Epicheirema');
    expect(e.displayTitle, 'epicheirema');
  });

  test('a file name with a space becomes a hyphenated id', () {
    expect(
      slugForFileName('bidiurnal-seismic pulse.md'),
      'bidiurnal-seismic-pulse',
    );
  });

  test('G-series lead line `*noun* · /ipa/ · …` gives the part of speech', () {
    expect(_fixture('g-series-gamut.md').partOfSpeech, 'noun');
    final e = parseEntry(
      '---\ntype: dictionary-seed\n---\n## gamut\n'
      '*adjective* • `/x/` • **5 letters**\n\n### etymology\nx\n',
      fileName: 'gamut.md',
    );
    expect(e.partOfSpeech, 'adjective');
    for (final String pos in <String>[
      'noun, adjective, verb',
      'noun phrase (Spanish loan-phrase)',
      'noun (plural)',
    ]) {
      final m = parseEntry(
        '---\ntype: dictionary-seed\n---\n## gap\n*$pos* · `/x/`\n',
        fileName: 'gap.md',
      );
      expect(m.partOfSpeech, pos);
    }
    // Ordinary italic prose under the title is not a part of speech.
    final prose = parseEntry(
      '---\ntype: dictionary-seed\n---\n## gamut\n'
      '*a word for the whole range of things*\n',
      fileName: 'gamut.md',
    );
    expect(prose.partOfSpeech, isNull);
  });

  test('a plain first line that is the file word is the title '
      '(pulchritude.md, typed on GitHub)', () {
    final e = parseEntry(
      File('test/fixtures/corpus/plain-title.md').readAsStringSync(),
      fileName: 'pulchritude.md',
    );
    expect(e.title, 'pulchritude');
    expect(e.definition, contains('11-letter surprisingly-musical word'));
    expect(e.related.first.target, 'beautiful');
    expect(
      e.warnings.map((w) => w.kind),
      isNot(contains(ParseWarningKind.missingDefinition)),
    );

    // Any other first line stays text, never a title.
    final note = parseEntry(
      'A note about words\n\n### etymology\nx\n',
      fileName: 'gamut.md',
    );
    expect(note.title, 'gamut');
  });

  test('a heading inside a code fence does not stop a plain title', () {
    final e = parseEntry(
      'gamut\n\n### definitions\nA range.\n\n```text\n# example\n```\n'
      '\n### synonyms\nscope\n',
      fileName: 'gamut.md',
    );
    expect(e.title, 'gamut');
    expect(e.definition, 'A range.');
  });

  test('a stray heading mark never reaches the definition', () {
    for (final String body in <String>[
      'A range.\n###',
      '###\nA range.',
      '### \nA range.',
      '###\t \nA range.',
    ]) {
      final e = parseEntry(
        '## gamut\n### definitions\n$body\n### synonyms\nscope\n',
        fileName: 'gamut.md',
      );
      expect(e.definition, 'A range.');
    }
  });
}
