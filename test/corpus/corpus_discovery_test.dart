import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexomasticon/features/corpus/data/corpus_discovery.dart';
import 'package:lexomasticon/features/corpus/domain/corpus_discovery.dart';

void main() {
  const String typed = '---\ntype: lexical_seed\n---\n# w\n';

  group('isCorpusFileName', () {
    test('accepts .md and its slips', () {
      expect(isCorpusFileName('word.md'), isTrue);
      expect(isCorpusFileName('agorasia,md'), isTrue);
      expect(isCorpusFileName('Word.MD'), isTrue);
      expect(isCorpusFileName('extensionless'), isTrue);
    });

    test('refuses hidden, denied and other files', () {
      expect(isCorpusFileName('.hidden.md'), isFalse);
      expect(isCorpusFileName('README.md'), isFalse);
      expect(isCorpusFileName('template.md'), isFalse);
      expect(isCorpusFileName('Lexomasticon-entry-template.md'), isFalse);
      expect(isCorpusFileName('test-file-03.md'), isFalse);
      expect(isCorpusFileName('text-file-22.md'), isFalse);
      expect(isCorpusFileName('photo.png'), isFalse);
    });
  });

  group('isCorpusSource', () {
    test('typed front matter or Dense Obsidian labels', () {
      expect(isCorpusSource(typed), isTrue);
      expect(isCorpusSource('# d\n\n**Etymology** From Latin.\n'), isTrue);
      expect(isCorpusSource('## h\n\n### etymology\nFrom Greek.\n'), isTrue);
    });

    test('doubled heading marks without front matter (client 30 Nov)', () {
      // He removed the front matter from words written `### ### definitions`;
      // 23 of them dropped out of the app.
      expect(isCorpusSource('## ## h\n\n### ### definitions\n1. A.\n'), isTrue);
      // Seven hashes in a row is not a heading (the parser can't read it).
      expect(isCorpusSource('# h\n\n####### definitions\n1. A.\n'), isFalse);
    });

    test('untyped front matter and plain notes are not entries', () {
      expect(isCorpusSource('---\ntitle: x\n---\n# x\n'), isFalse);
      expect(isCorpusSource('# plain\n\nJust notes.\n'), isFalse);
    });
  });

  test(
    'discoverCorpus reads the root only, never funnel/ or other folders',
    () {
      final Directory dir = Directory.systemTemp.createTempSync('discover');
      addTearDown(() => dir.deleteSync(recursive: true));
      File('${dir.path}/root word.md').writeAsStringSync(typed);
      File('${dir.path}/slip,md').writeAsStringSync(typed);
      File('${dir.path}/bare').writeAsStringSync(typed);
      File('${dir.path}/.hidden.md').writeAsStringSync(typed);
      File('${dir.path}/template.md').writeAsStringSync(typed);
      File('${dir.path}/untyped.md').writeAsStringSync('# u\n\nnotes\n');
      for (final String sub in <String>['funnel/inbox', 'funnel/review/r1']) {
        Directory('${dir.path}/$sub').createSync(recursive: true);
        File('${dir.path}/$sub/hidden word.md').writeAsStringSync(typed);
      }
      final CorpusPlan plan = discoverCorpus(dir);
      expect(
        plan.included.keys,
        unorderedEquals(<String>['root-word', 'slip', 'bare']),
      );
      expect(plan.skipped, containsAll(<String>['template.md', 'untyped.md']));
      expect(plan.nearMisses, unorderedEquals(<String>['slip,md', 'bare']));
    },
  );
}
