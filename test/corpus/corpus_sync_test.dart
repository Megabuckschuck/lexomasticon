import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/sync_corpus.dart';

void main() {
  test('assets/corpus matches the entry files at the repo root', () {
    final root = Directory.current;
    final plan = planCorpus(root);
    expect(plan.included, isNotEmpty);
    expect(
      corpusDrift(plan, root),
      isEmpty,
      reason:
          'assets/corpus is out of date. Run: dart run tool/sync_corpus.dart',
    );
  });

  test('assets/extras matches the .html pages at the repo root', () {
    final root = Directory.current;
    expect(planExtras(root), isNotEmpty);
    expect(
      extrasDrift(root),
      isEmpty,
      reason:
          'assets/extras is out of date. Run: dart run tool/sync_corpus.dart',
    );
  });

  test('root .html pages become extras, spaces as dashes', () {
    final dir = Directory.systemTemp.createTempSync('extras_sync');
    addTearDown(() => dir.deleteSync(recursive: true));
    File('${dir.path}/My Page.HTML').writeAsStringSync('<p>x</p>');
    File('${dir.path}/word.md').writeAsStringSync('---\ntype: x\n---\n');
    Directory('${dir.path}/funnel').createSync();
    File('${dir.path}/funnel/inner.html').writeAsStringSync('<p>y</p>');
    expect(planExtras(dir).keys, <String>['My-Page.HTML']);
    expect(extrasDrift(dir), <String>['missing: My-Page.HTML']);
  });

  test('typed root files are entries, misnamed ones too (and reported)', () {
    final dir = Directory.systemTemp.createTempSync('corpus_sync');
    addTearDown(() => dir.deleteSync(recursive: true));
    File(
      '${dir.path}/Word One.md',
    ).writeAsStringSync('markdown\n---\ntype: lexical_seed\n---\n# w');
    File('${dir.path}/notes.md').writeAsStringSync('---\ntitle: x\n---\n');
    File('${dir.path}/README.md').writeAsStringSync('---\ntype: x\n---\n');
    File('${dir.path}/typo,md').writeAsStringSync('---\ntype: x\n---\n');
    File(
      '${dir.path}/noted.md',
    ).writeAsStringSync('A note: noted.md\n\nmarkdown\n---\ntype: x\n---\n# n');
    File('${dir.path}/photo.png').writeAsStringSync('');
    // Pasted straight from Obsidian: no front matter, Dense Obsidian labels.
    File(
      '${dir.path}/dense.md',
    ).writeAsStringSync('# DENSE\n\n**Etymology** From Latin.\n');
    File(
      '${dir.path}/headed.md',
    ).writeAsStringSync('markdown\n## headed\n\n### etymology\nFrom Greek.\n');
    File('${dir.path}/plain.md').writeAsStringSync('# plain\n\nJust notes.\n');
    // The client's template doc, renamed from template.md.
    File(
      '${dir.path}/Lexomasticon-entry-template.md',
    ).writeAsStringSync('# Template\n\n**Etymology** From Latin.\n');
    final plan = planCorpus(dir);
    expect(
      plan.included.keys,
      unorderedEquals(<String>['dense', 'headed', 'noted', 'typo', 'word-one']),
    );
    expect(
      plan.skipped,
      containsAll(<String>[
        'README.md',
        'notes.md',
        'plain.md',
        'Lexomasticon-entry-template.md',
      ]),
    );
    expect(plan.nearMisses, <String>['typo,md']);
    expect(
      corpusDrift(plan, dir),
      containsAll(<String>['missing: word-one.md', 'missing: typo.md']),
    );
  });

  test('entries under funnel/ are never synced (inbox and review)', () {
    final dir = Directory.systemTemp.createTempSync('corpus_sync_funnel');
    addTearDown(() => dir.deleteSync(recursive: true));
    const typed = '---\ntype: lexical_seed\n---\n# w\n';
    File('${dir.path}/word.md').writeAsStringSync(typed);
    for (final sub in <String>['funnel', 'funnel/inbox', 'funnel/review/r1']) {
      Directory('${dir.path}/$sub').createSync(recursive: true);
      File('${dir.path}/$sub/waiting.md').writeAsStringSync(typed);
    }
    expect(planCorpus(dir).included.keys, <String>['word']);
  });
}
