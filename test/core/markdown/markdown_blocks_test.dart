import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/core/markdown/entry_parser.dart';
import 'package:lexomasticon/core/markdown/markdown_blocks.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';

List<String> _shapes(String body) =>
    MarkdownBlocks.parse(body).map((b) => '$b').toList();

void main() {
  test('paragraph lines join; blank lines split paragraphs', () {
    expect(_shapes('one\ntwo\n\nthree'), <String>['one two', 'three']);
  });

  test('a heading mark with no words is dropped (zizz.md)', () {
    expect(_shapes('one\n###\ntwo\n### '), <String>['one', 'two']);
  });

  test('bullets, nesting and numbered items', () {
    expect(_shapes('* a\n  * b\n1. c\n- d'), <String>[
      '* a',
      '  * b',
      '* c',
      '* d',
    ]);
  });

  test('bold, italic and wiki-links become runs with no symbols', () {
    final blocks = MarkdownBlocks.parse(
      '* **Lying:** stating [[false-belief|falsehoods]] _often_',
    );
    expect(blocks.single.kind, MdBlockKind.bullet);
    final runs = blocks.single.runs;
    expect(runs[0], const MdRun('Lying:', bold: true));
    expect(runs[1], const MdRun(' stating '));
    expect(
      runs[2],
      const MdRun('falsehoods', link: LinkRef('false-belief', 'falsehoods')),
    );
    expect(runs[3], const MdRun(' '));
    expect(runs[4], const MdRun('often', italic: true));
    expect(blocks.single.plainText, 'Lying: stating falsehoods often');
  });

  test('code marks around words and links are dropped (Copilot pastes)', () {
    // limpet.md: seeds for yaud (`(4)` `[[mare]]`, `(5)` `[[workhorse]]`)
    final block = MarkdownBlocks.parse(
      'seeds (`(4)` `[[mare]]`, `(5)` `[[workhorse]]`) at `(7)`; lone ` mark',
    ).single;
    expect(
      block.plainText,
      'seeds ((4) mare, (5) workhorse) at (7); lone mark',
    );
    expect(
      block.runs.where((r) => r.link != null).map((r) => r.link!.target),
      <String>['mare', 'workhorse'],
    );
  });

  test('arrows read as →; rules and fences are dropped', () {
    expect(
      _shapes('* [[rhetoric-core]] -> [[epicheirema]]\n---\n```\nx\n```'),
      <String>['* [[rhetoric-core]] → [[epicheirema]]', 'x'],
    );
  });

  test('image placeholders from chat pastes are removed', () {
    expect(
      _shapes(
        'Truth is clear [image_aJCidX.png]. Next [image__yoNf9.png] line',
      ),
      <String>['Truth is clear. Next line'],
    );
  });

  test('no image placeholder survives in any bundled entry', () {
    for (final f in Directory('assets/corpus').listSync().whereType<File>()) {
      final entry = parseEntry(f.readAsStringSync(), fileName: f.path);
      expect(
        entry.definition ?? '',
        isNot(contains('[image_')),
        reason: entry.id,
      );
      for (final s in entry.sections) {
        for (final sec in <Section>[s, ...s.subsections]) {
          for (final b in MarkdownBlocks.parse(sec.rawBody)) {
            expect(b.plainText, isNot(contains('[image_')), reason: entry.id);
          }
        }
      }
    }
  });

  test('Lexomasticon keeps its casing', () {
    expect(_shapes('the lexomasticon way'), <String>['the Lexomasticon way']);
  });

  test('no markdown symbols survive in any bundled section', () {
    final symbols = RegExp(r'\*\*|\[\[|\]\]|^#|`|^>');
    for (final f in Directory('assets/corpus').listSync().whereType<File>()) {
      final entry = parseEntry(f.readAsStringSync(), fileName: f.path);
      for (final s in entry.sections) {
        for (final sec in <Section>[s, ...s.subsections]) {
          for (final b in MarkdownBlocks.parse(sec.rawBody)) {
            expect(
              b.plainText,
              isNot(matches(symbols)),
              reason: '${entry.id} / ${sec.heading}: ${b.plainText}',
            );
          }
        }
      }
    }
  });
}
