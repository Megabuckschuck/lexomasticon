import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexomasticon/core/markdown/entry_parser.dart';
import 'package:lexomasticon/features/corpus/domain/versioning_trim.dart';
import 'package:lexomasticon/features/funnel/domain/copilot_prompt.dart';
import 'package:lexomasticon/features/funnel/domain/funnel_checks.dart';
import 'package:lexomasticon/features/funnel/domain/library_scan.dart';

void main() {
  group('library scan', () {
    test('lists each word with its American spellings, nothing changed', () {
      final String md = libraryScanMarkdown(<ScanSubject>[
        (
          slug: 'hungry',
          file: 'hungry.md',
          source: '',
          entry: parseEntry(
            '## hungry\n\n### etymology\nIts color.\n\n### definitions\nThe center.\n',
            fileName: 'hungry.md',
          ),
        ),
        (
          slug: 'wisdom',
          file: 'wisdom.md',
          source: '',
          entry: parseEntry(
            '## wisdom\n\n### definitions\nColour.\n',
            fileName: 'wisdom.md',
          ),
        ),
      ]);
      expect(md, contains('nothing has been changed'));
      expect(md, contains('## [hungry](../hungry.md)'));
      expect(md, contains('color → colour'));
      expect(md, contains('center → centre'));
      expect(md, isNot(contains('wisdom.md')));
      expect(md, contains('1 of 2 words have American spellings'));
    });

    test('lists capitals that are not names, per word', () {
      final String md = libraryScanMarkdown(<ScanSubject>[
        (
          slug: 'hungry',
          file: 'hungry.md',
          source: '',
          entry: parseEntry(
            '---\ntype: dictionary-seed\n---\n## hungry\n\n'
            '### lexical family\n* **Related Entries**: [[Peckish]] • [[Everest]]\n'
            '* **Family Theme**: Metabolic Deprivation\n\n'
            '### lexomasticon continuum\n(1) peckish → **(7) Hungry**\n',
            fileName: 'hungry.md',
          ),
        ),
        (
          slug: 'everest',
          file: 'everest.md',
          source: '',
          entry: parseEntry(
            '---\ntype: dictionary-seed\nis_proper_noun: true\n---\n## Everest\n',
            fileName: 'everest.md',
          ),
        ),
      ]);
      expect(md, contains('## [hungry](../hungry.md)'));
      expect(md, contains('- capitals: Peckish, Hungry'));
      expect(md, isNot(contains('Everest,')));
      expect(md, isNot(contains('Metabolic')));
      expect(md, contains('1 of 2 words have capitals'));
    });

    test('gives the line of each problem in the word file', () {
      const String source =
          '---\ntype: dictionary-seed\n---\n## hungry\n\n'
          '### etymology\nA long line, then its color.\n\n'
          '### lexical family\n* **Related Entries**: [[Peckish]]\n';
      final String md = libraryScanMarkdown(<ScanSubject>[
        (
          slug: 'hungry',
          file: 'hungry.md',
          source: source,
          entry: parseEntry(source, fileName: 'hungry.md'),
        ),
      ]);
      expect(
        md,
        contains('- [line 7](../hungry.md?plain=1#L7): color → colour'),
      );
      expect(
        md,
        contains('- capitals: Peckish ([line 10](../hungry.md?plain=1#L10))'),
      );
    });

    test('links each word to its file, spaces and quotes encoded', () {
      // Client 30 Nov: one tap from the list to the file on GitHub.
      const String source =
          '## quai\n\n### lexical family\n'
          '* **Related Entries**: [[Seine]] • [[Shoal]]\n';
      final String md = libraryScanMarkdown(<ScanSubject>[
        (
          slug: 'quai-d’orsay',
          file: 'quai d’orsay.md',
          source: source,
          entry: parseEntry(source, fileName: 'quai d’orsay.md'),
        ),
      ]);
      const String url = '../quai%20d%E2%80%99orsay.md';
      expect(md, contains('## [quai-d’orsay]($url)'));
      expect(md, contains('[line 4]($url?plain=1#L4)'));
    });

    test('words in the translations and Morse blocks are not flagged', () {
      // Client 28 Nov: Spanish "valor" (equipollent) and "vapor"
      // (gangbusters) were flagged as American.
      const String source =
          '## equipollent\n\n### definitions\nEqual in force.\n\n'
          '<details>\n<summary>Global Translations (21 Languages)</summary>\n\n'
          '* **Spanish (Español):** equivalente en fuerza o valor\n'
          '</details>\n\n'
          '<details>\n<summary><strong>Morse Code</strong></summary>\n'
          'vapor\n</details>\n';
      final String md = libraryScanMarkdown(<ScanSubject>[
        (
          slug: 'equipollent',
          file: 'equipollent.md',
          source: source,
          entry: parseEntry(source, fileName: 'equipollent.md'),
        ),
      ]);
      expect(md, isNot(contains('equipollent.md')));
    });
  });

  group('Copilot prompt', () {
    final String prompt = copilotPrompt(
      example: '## hungry\n\n### etymology\nx',
    );

    test('names every required template section, in order', () {
      int at = -1;
      for (final TemplateSection s in kEpicheiremaRequired) {
        final int i = prompt.indexOf(s.name);
        expect(i, greaterThan(at), reason: s.name);
        at = i;
      }
      expect(prompt, contains(kTemplateVersion));
    });

    test('ends with the four version fields and nothing after', () {
      for (final String f in kVersionFields) {
        expect(prompt, contains(f));
      }
      expect(prompt.toLowerCase(), contains('nothing after the versioning'));
      expect(prompt, contains('British'));
    });

    test('the example loses paste leftovers', () {
      final String p = copilotPrompt(example: 'markdown\n```\n## w\n```');
      expect(p, isNot(contains('markdown\n')));
      expect(p, contains('## w'));
    });

    test('carries the example entry as given', () {
      expect(prompt, contains('## hungry\n\n### etymology\nx'));
    });
    test(
      'lowercase rule; the example family links and continuum lowercased',
      () {
        final String p = copilotPrompt(
          example:
              '## hungry\n\n### lexical family\n'
              '* **Related Entries**: [[Peckish]] • [[Famished]]\n'
              '* **Family Theme**: Metabolic Deprivation\n\n'
              '### lexomasticon continuum\n'
              '(1) Peckish → **(7) Hungry** → (12) Famished\n\n'
              '### discovery value\nHungry anchors it.\n',
        );
        expect(p, contains('lowercase'));
        expect(p, contains('[[peckish]] • [[famished]]'));
        expect(p, contains('(1) peckish → **(7) hungry** → (12) famished'));
        expect(p, contains('Metabolic Deprivation'));
        expect(p, contains('Hungry anchors it.'));
      },
    );
  });

  test('funnel/COPILOT-PROMPT.md is up to date with prompt-example.md', () {
    // Regenerate with: dart run tool/funnel.dart prompt
    final String prompt = copilotPrompt(
      example: File('funnel/prompt-example.md').readAsStringSync(),
    );
    expect(File('funnel/COPILOT-PROMPT.md').readAsStringSync(), prompt);
    expect(prompt, contains('No front matter'));
    expect(prompt, isNot(contains('type: dictionary-seed')));
    expect(prompt, isNot(contains('Epicheirema entry')));
    expect(prompt, contains('same layout as the example below'));
    expect(prompt, contains('one markdown code block'));
  });

  test('funnel/inbox/.gitkeep is committed, so the inbox folder stays', () {
    // Git drops empty folders; the client must always find funnel/inbox.
    expect(File('funnel/inbox/.gitkeep').existsSync(), isTrue);
  });
}
