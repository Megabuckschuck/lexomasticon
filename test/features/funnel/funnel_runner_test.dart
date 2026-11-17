import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexomasticon/features/funnel/data/funnel_runner.dart';
import 'package:lexomasticon/features/funnel/domain/review_list.dart';

String _entry(String word, {String related = ''}) =>
    '---\ntype: dictionary-seed\n---\n'
    '## $word\n\n*$word (noun)*\n\n'
    '### etymology\nFrom Latin.\n\n'
    '### definitions\n* **Elementary**: a $word.\n\n'
    '### usage examples\n* **Daily**: a $word.\n\n'
    '### lexical family\n* **Related Entries**: $related\n\n'
    '### synonyms\n* alike\n\n### antonyms\n* unlike\n\n'
    '### lexomasticon continuum\n(1) low → **(7) $word** → (12) high\n\n'
    '### versioning\n* **Lexomasticon Edition**: 1.4\n';

void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('funnel');
    File('${root.path}/library.md').writeAsStringSync(_entry('library'));
  });
  tearDown(() => root.deleteSync(recursive: true));

  void inbox(String path, String content) {
    File('${root.path}/funnel/inbox/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(content);
  }

  List<Directory> reviewDirs() {
    final Directory d = Directory('${root.path}/funnel/review');
    if (!d.existsSync()) {
      return <Directory>[];
    }
    return d.listSync().whereType<Directory>().toList();
  }

  ReviewMeta metaOf(Directory d) => ReviewMeta.fromJson(
    jsonDecode(File('${d.path}/meta.json').readAsStringSync())
        as Map<String, Object?>,
  );

  String idFor(String slug) =>
      reviewDirs().map(metaOf).firstWhere((m) => m.slug == slug).id;

  String tickBody(FunnelReport r, Iterable<String> ids) {
    String body = r.issues.map((i) => i.body).join('\n');
    for (final String id in ids) {
      body = body.replaceFirst('- [ ] $id', '- [x] $id');
    }
    return body;
  }

  test('process: inbox → one review folder per word, inbox emptied', () {
    inbox('batch.md', '${_entry('alpha')}\n\n${_entry('beta')}');
    inbox('sub/gamma.md', '${_entry('gamma')}\nShall I write another?\n');
    final FunnelReport r = FunnelRunner(root).run();
    final List<Directory> dirs = reviewDirs();
    expect(dirs, hasLength(3));
    for (final Directory d in dirs) {
      final String id = d.uri.pathSegments.where((s) => s.isNotEmpty).last;
      expect(isReviewId(id), isTrue);
      for (final String f in <String>['entry.md', 'source.md', 'meta.json']) {
        expect(File('${d.path}/$f').existsSync(), isTrue, reason: f);
      }
    }
    final Directory g = dirs.firstWhere((d) => metaOf(d).slug == 'gamma');
    expect(
      File('${g.path}/entry.md').readAsStringSync(),
      isNot(contains('Shall I')),
    );
    expect(File('${g.path}/source.md').readAsStringSync(), contains('Shall I'));
    expect(
      Directory(
        '${root.path}/funnel/inbox',
      ).listSync(recursive: true).whereType<File>(),
      isEmpty,
    );
    expect(r.issues.single.number, isNull);
    expect(r.issues.single.body, contains('· alpha'));
    expect(File('${root.path}/funnel/review/SUMMARY.md').existsSync(), isTrue);
    expect(
      File('${root.path}/funnel/next-words.md').readAsStringSync(),
      contains('- alike'),
    );
  });

  test('two byte-identical entries in one run are two review items', () {
    inbox('a/same.md', _entry('same'));
    inbox('b/same.md', _entry('same'));
    FunnelRunner(root).run();
    final List<ReviewMeta> metas = reviewDirs().map(metaOf).toList();
    expect(metas, hasLength(2));
    expect(metas.map((m) => m.id).toSet(), hasLength(2));
    expect(
      metas.expand((m) => m.problems).map((p) => p.code.name),
      contains('duplicateInBatch'),
    );
  });

  test('approve: a ticked word moves to the root, byte for byte', () {
    inbox('alpha.md', _entry('alpha'));
    inbox('beta.md', _entry('beta'));
    final FunnelReport first = FunnelRunner(root).run();
    final String alpha = idFor('alpha');
    final String entryText = File(
      '${root.path}/funnel/review/$alpha/entry.md',
    ).readAsStringSync();
    final FunnelReport second = FunnelRunner(root).run(
      issues: <IssueSnapshot>[
        IssueSnapshot(1, tickBody(first, <String>[alpha])),
      ],
    );
    expect(File('${root.path}/alpha.md').readAsStringSync(), entryText);
    expect(
      Directory('${root.path}/funnel/review/$alpha').existsSync(),
      isFalse,
    );
    expect(second.approved, <String>['alpha']);
    expect(second.issues.single.number, 1);
    expect(second.issues.single.body, isNot(contains(alpha)));
    expect(second.issues.single.body, contains('· beta'));
  });

  test('the tick in the event body counts even if the issue was redrawn', () {
    inbox('alpha.md', _entry('alpha'));
    final FunnelReport first = FunnelRunner(root).run();
    final String alpha = idFor('alpha');
    FunnelRunner(root).run(
      issues: <IssueSnapshot>[IssueSnapshot(1, first.issues.single.body)],
      event: IssueSnapshot(1, tickBody(first, <String>[alpha])),
    );
    expect(File('${root.path}/alpha.md').existsSync(), isTrue);
  });

  test('an event body from another issue is ignored', () {
    inbox('alpha.md', _entry('alpha'));
    final FunnelReport first = FunnelRunner(root).run();
    FunnelRunner(root).run(
      issues: <IssueSnapshot>[IssueSnapshot(1, first.issues.single.body)],
      event: IssueSnapshot(99, tickBody(first, <String>[idFor('alpha')])),
    );
    expect(File('${root.path}/alpha.md').existsSync(), isFalse);
  });

  test('approve refuses blocked words, even with a box typed by hand', () {
    inbox('junk.md', '---\ntype: lexical_seed\n---\nrandom emoji notes\n');
    final FunnelReport first = FunnelRunner(root).run();
    final String id = reviewDirs().map(metaOf).single.id;
    final String body = first.issues.single.body.replaceFirst(
      '- $id',
      '- [x] $id',
    );
    final FunnelReport r = FunnelRunner(
      root,
    ).run(issues: <IssueSnapshot>[IssueSnapshot(1, body)]);
    expect(r.refused.single, contains('needs fixing'));
    expect(
      root.listSync().whereType<File>().map((f) => f.uri.pathSegments.last),
      <String>['library.md'],
    );
  });

  test('approve never overwrites a root file', () {
    inbox('alpha.md', _entry('alpha'));
    final FunnelReport first = FunnelRunner(root).run();
    File('${root.path}/alpha.md').writeAsStringSync('mine');
    final FunnelReport r = FunnelRunner(root).run(
      issues: <IssueSnapshot>[
        IssueSnapshot(1, tickBody(first, <String>[idFor('alpha')])),
      ],
    );
    expect(File('${root.path}/alpha.md').readAsStringSync(), 'mine');
    expect(r.refused.single, contains('already'));
  });

  test('a tampered meta.json cannot write outside the root', () {
    inbox('alpha.md', _entry('alpha'));
    final FunnelReport first = FunnelRunner(root).run();
    final String id = idFor('alpha');
    final File meta = File('${root.path}/funnel/review/$id/meta.json');
    final Map<String, Object?> json =
        jsonDecode(meta.readAsStringSync()) as Map<String, Object?>;
    meta.writeAsStringSync(
      jsonEncode(<String, Object?>{...json, 'slug': '../evil'}),
    );
    final FunnelReport r = FunnelRunner(root).run(
      issues: <IssueSnapshot>[
        IssueSnapshot(1, tickBody(first, <String>[id])),
      ],
    );
    expect(File('${root.parent.path}/evil.md').existsSync(), isFalse);
    expect(r.approved, isEmpty);
    expect(r.refused.single, contains('alpha'));
  });

  test('reconcile: deleting a review folder rejects the word', () {
    inbox('alpha.md', _entry('alpha', related: '[[ghost]]'));
    inbox('beta.md', _entry('beta'));
    final FunnelReport first = FunnelRunner(root).run();
    expect(
      File('${root.path}/funnel/next-words.md').readAsStringSync(),
      contains('ghost'),
    );
    final String alpha = idFor('alpha');
    Directory('${root.path}/funnel/review/$alpha').deleteSync(recursive: true);
    final FunnelReport r = FunnelRunner(
      root,
    ).run(issues: <IssueSnapshot>[IssueSnapshot(1, first.issues.single.body)]);
    expect(r.issues.single.body, isNot(contains(alpha)));
    expect(r.issues.single.body, contains('· beta'));
    expect(
      File('${root.path}/funnel/next-words.md').readAsStringSync(),
      isNot(contains('ghost')),
    );
  });

  test('empty review list closes the old issues', () {
    inbox('alpha.md', _entry('alpha'));
    final FunnelReport first = FunnelRunner(root).run();
    final FunnelReport r = FunnelRunner(root).run(
      issues: <IssueSnapshot>[
        IssueSnapshot(1, tickBody(first, <String>[idFor('alpha')])),
        const IssueSnapshot(2, 'old'),
      ],
    );
    expect(r.issues, isEmpty);
    expect(r.close, <int>[1, 2]);
  });

  test('dry run changes nothing', () {
    inbox('alpha.md', _entry('alpha'));
    final FunnelReport r = FunnelRunner(root, dryRun: true).run();
    expect(r.processed, <String>['alpha']);
    expect(reviewDirs(), isEmpty);
    expect(File('${root.path}/funnel/inbox/alpha.md').existsSync(), isTrue);
    expect(File('${root.path}/funnel/next-words.md').existsSync(), isFalse);
  });

  test('a word already on review is flagged on re-upload, not overwritten', () {
    inbox('alpha.md', _entry('alpha'));
    FunnelRunner(root).run();
    final String first = idFor('alpha');
    inbox('alpha.md', _entry('alpha'));
    FunnelRunner(root).run();
    final List<ReviewMeta> metas = reviewDirs().map(metaOf).toList();
    expect(metas, hasLength(2));
    final ReviewMeta second = metas.firstWhere((m) => m.id != first);
    expect(second.problems.map((p) => p.detail), contains(first));
  });

  test('names in funnel/settings.md keep their capital', () {
    inbox('alpha.md', _entry('alpha', related: '[[Gambrinus]] • [[Peckish]]'));
    File('${root.path}/funnel/settings.md')
      ..createSync(recursive: true)
      ..writeAsStringSync('Next list limit: 50\nNames: Gambrinus\n');
    FunnelRunner(root).run();
    final List<String> caps = <String>[
      for (final p in reviewDirs().map(metaOf).single.problems)
        if (p.code.name == 'capitalNotName') p.detail ?? '',
    ];
    expect(caps, <String>['Peckish']);
  });
}
