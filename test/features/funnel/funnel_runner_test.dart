import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexomasticon/features/funnel/data/funnel_runner.dart';
import 'package:lexomasticon/features/funnel/domain/funnel_checks.dart';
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
    // Gerard's list for his own Extras pages (18 Dec): the library only,
    // not words still waiting for a tick.
    final List<String> listed = File(
      '${root.path}/funnel/library-words.md',
    ).readAsLinesSync().where((String l) => l.startsWith('- ')).toList();
    expect(listed, <String>['- library: a library.']);
  });

  test('the same word twice in one file: one review item, the later one', () {
    // Client 30 Nov: double saves get one line, newest kept.
    inbox(
      'batch.md',
      '${_entry('same')}\n\n'
          '${_entry('same').replaceFirst('From Latin.', 'Later.')}',
    );
    final FunnelReport r = FunnelRunner(root).run();
    final List<Directory> dirs = reviewDirs();
    expect(dirs, hasLength(1));
    expect(
      File('${dirs.single.path}/entry.md').readAsStringSync(),
      contains('Later.'),
    );
    expect(r.issues.single.body.split('· same'), hasLength(2));
  });

  test('the same word in two files of one run: both stay for review', () {
    // File names say nothing about which was saved last (review FUNNEL-002).
    inbox('z/same.md', _entry('same'));
    inbox('a/same.md', _entry('same').replaceFirst('From Latin.', 'Other.'));
    FunnelRunner(root).run();
    final List<ReviewMeta> metas = reviewDirs().map(metaOf).toList();
    expect(metas, hasLength(2));
    for (final ReviewMeta m in metas) {
      final ReviewMeta other = metas.firstWhere((o) => o.id != m.id);
      expect(m.problems.map((p) => p.detail), contains(other.id));
    }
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
        IssueSnapshot(1, tickBody(first, <String>[alpha]), ownerEdited: true),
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
    // The word list follows the tick: alpha joins, beta still waits.
    final List<String> listed = File(
      '${root.path}/funnel/library-words.md',
    ).readAsLinesSync().where((String l) => l.startsWith('- ')).toList();
    expect(listed, <String>['- alpha: a alpha.', '- library: a library.']);
  });

  test('a linked report is replaced, its target left alone', () {
    final File target = File('${root.path}/library.md');
    final String before = target.readAsStringSync();
    Directory('${root.path}/funnel').createSync(recursive: true);
    Link('${root.path}/funnel/library-words.md').createSync(target.path);
    FunnelRunner(root).run();
    expect(target.readAsStringSync(), before);
    expect(
      FileSystemEntity.isLinkSync('${root.path}/funnel/library-words.md'),
      isFalse,
    );
  });

  test('the tick in the event body counts even if the issue was redrawn', () {
    inbox('alpha.md', _entry('alpha'));
    final FunnelReport first = FunnelRunner(root).run();
    final String alpha = idFor('alpha');
    FunnelRunner(root).run(
      issues: <IssueSnapshot>[IssueSnapshot(1, first.issues.single.body)],
      event: IssueSnapshot(
        1,
        tickBody(first, <String>[alpha]),
        ownerEdited: true,
      ),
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
    ).run(issues: <IssueSnapshot>[IssueSnapshot(1, body, ownerEdited: true)]);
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
        IssueSnapshot(
          1,
          tickBody(first, <String>[idFor('alpha')]),
          ownerEdited: true,
        ),
      ],
    );
    expect(File('${root.path}/alpha.md').readAsStringSync(), 'mine');
    expect(r.refused.single, contains('already'));
  });

  test('a re-uploaded word is flagged on the list; ticking replaces it', () {
    final String newer = _entry('library').replaceFirst('From Latin.', 'New.');
    inbox('library.md', newer);
    final FunnelReport first = FunnelRunner(root).run();
    final String id = idFor('library');
    expect(
      first.issues.single.body,
      contains('- [ ] $id · library · already in the library'),
    );
    final FunnelReport r = FunnelRunner(root).run(
      issues: <IssueSnapshot>[
        IssueSnapshot(1, tickBody(first, <String>[id]), ownerEdited: true),
      ],
    );
    expect(r.approved, <String>['library']);
    expect(
      File('${root.path}/library.md').readAsStringSync(),
      contains('New.'),
    );
    expect(Directory('${root.path}/funnel/review/$id').existsSync(), isFalse);
  });

  test('a re-upload replaces the old file in place, keeping its name', () {
    // Links go by file name (`[[old-alpha]]`), so the name must not change.
    File('${root.path}/Old-Alpha.md').writeAsStringSync(_entry('alpha'));
    inbox('alpha.md', _entry('alpha').replaceFirst('From Latin.', 'New.'));
    final FunnelReport first = FunnelRunner(root).run();
    final FunnelReport r = FunnelRunner(root).run(
      issues: <IssueSnapshot>[
        IssueSnapshot(
          1,
          tickBody(first, <String>[idFor('alpha')]),
          ownerEdited: true,
        ),
      ],
    );
    expect(r.approved, <String>['alpha']);
    expect(
      File('${root.path}/Old-Alpha.md').readAsStringSync(),
      contains('New.'),
    );
    expect(File('${root.path}/alpha.md').existsSync(), isFalse);
  });

  test('two library files for one word: nothing is replaced', () {
    File('${root.path}/zeta.md').writeAsStringSync(_entry('library'));
    inbox('new.md', _entry('library').replaceFirst('From Latin.', 'New.'));
    final FunnelReport first = FunnelRunner(root).run();
    final FunnelReport r = FunnelRunner(root).run(
      issues: <IssueSnapshot>[
        IssueSnapshot(
          1,
          tickBody(first, <String>[metaOf(reviewDirs().single).id]),
          ownerEdited: true,
        ),
      ],
    );
    expect(r.refused.single, contains('more than one library file'));
    expect(
      File('${root.path}/library.md').readAsStringSync(),
      isNot(contains('New.')),
    );
    expect(
      File('${root.path}/zeta.md').readAsStringSync(),
      isNot(contains('New.')),
    );
  });

  test('a word that reached the library after its line was drawn is not '
      'replaced until the line says so', () {
    inbox('alpha.md', _entry('alpha').replaceFirst('From Latin.', 'New.'));
    final FunnelReport first = FunnelRunner(root).run();
    final String id = idFor('alpha');
    expect(first.issues.single.body, isNot(contains('already in the library')));
    File('${root.path}/alpha.md').writeAsStringSync(_entry('alpha'));
    final FunnelReport r = FunnelRunner(root).run(
      issues: <IssueSnapshot>[
        IssueSnapshot(1, tickBody(first, <String>[id]), ownerEdited: true),
      ],
    );
    expect(r.refused.single, contains('tick it again'));
    expect(
      File('${root.path}/alpha.md').readAsStringSync(),
      isNot(contains('New.')),
    );
    expect(
      r.issues.single.body,
      contains('$id · alpha · already in the library'),
    );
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
        IssueSnapshot(1, tickBody(first, <String>[id]), ownerEdited: true),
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
        IssueSnapshot(
          1,
          tickBody(first, <String>[idFor('alpha')]),
          ownerEdited: true,
        ),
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
    expect(File('${root.path}/funnel/library-words.md').existsSync(), isFalse);
  });

  test('a newer upload of a waiting word replaces it on the list', () {
    inbox('alpha.md', _entry('alpha'));
    FunnelRunner(root).run();
    final String first = idFor('alpha');
    inbox('alpha.md', _entry('alpha').replaceFirst('From Latin.', 'Newer.'));
    final FunnelReport r = FunnelRunner(root).run();
    final List<Directory> dirs = reviewDirs();
    expect(dirs, hasLength(1));
    expect(metaOf(dirs.single).id, isNot(first));
    expect(
      File('${dirs.single.path}/entry.md').readAsStringSync(),
      contains('Newer.'),
    );
    expect(r.issues.single.body, isNot(contains(first)));
  });

  test('a word waiting twice from one file keeps the later copy', () {
    // Client 1 Dec: 34 words from uploads made before the dedupe were
    // listed twice; the same rule clears them.
    inbox('batch.md', _entry('alpha'));
    FunnelRunner(root).run();
    final Directory first = reviewDirs().single;
    final ReviewMeta m = metaOf(first);
    const String later = 'r0000000000000000000000000000000f';
    final Directory copy = Directory('${root.path}/funnel/review/$later')
      ..createSync();
    File(
      '${copy.path}/entry.md',
    ).writeAsStringSync(_entry('alpha').replaceFirst('From Latin.', 'Later.'));
    File('${copy.path}/source.md').writeAsStringSync(_entry('alpha'));
    File('${copy.path}/meta.json').writeAsStringSync(
      jsonEncode(
        ReviewMeta(
          id: later,
          slug: m.slug,
          title: m.title,
          source: m.source,
          piece: m.piece + 1,
          problems: const <FunnelProblem>[],
        ).toJson(),
      ),
    );
    final FunnelReport r = FunnelRunner(root).run();
    expect(reviewDirs().map(metaOf).map((x) => x.id), <String>[later]);
    expect(r.dropped, <String>[m.slug]);
  });

  test('a waiting copy with cut text is never cleared', () {
    inbox('batch.md', '${_entry('alpha')}\nShall I go on?\n');
    FunnelRunner(root).run();
    final ReviewMeta m = metaOf(reviewDirs().single);
    const String later = 'r0000000000000000000000000000000f';
    final Directory copy = Directory('${root.path}/funnel/review/$later')
      ..createSync();
    File('${copy.path}/entry.md').writeAsStringSync(_entry('alpha'));
    File('${copy.path}/source.md').writeAsStringSync(_entry('alpha'));
    File('${copy.path}/meta.json').writeAsStringSync(
      jsonEncode(
        ReviewMeta(
          id: later,
          slug: m.slug,
          title: m.title,
          source: m.source,
          piece: m.piece + 1,
          problems: const <FunnelProblem>[],
        ).toJson(),
      ),
    );
    FunnelRunner(root).run();
    expect(reviewDirs(), hasLength(2));
  });

  test('a closing code fence after versioning does not count as cut text', () {
    // Client 1 Dec: his Copilot entries end with ```; 34 doubles stayed.
    inbox('batch.md', '${_entry('alpha')}\n```\n');
    FunnelRunner(root).run();
    final ReviewMeta m = metaOf(reviewDirs().single);
    expect(
      m.problems.map((p) => p.code),
      contains(ProblemCode.trimmedAfterVersioning),
    );
    const String later = 'r0000000000000000000000000000000f';
    final Directory copy = Directory('${root.path}/funnel/review/$later')
      ..createSync();
    File('${copy.path}/entry.md').writeAsStringSync(_entry('alpha'));
    File('${copy.path}/source.md').writeAsStringSync(_entry('alpha'));
    File('${copy.path}/meta.json').writeAsStringSync(
      jsonEncode(
        ReviewMeta(
          id: later,
          slug: m.slug,
          title: m.title,
          source: m.source,
          piece: m.piece + 1,
          problems: m.problems,
        ).toJson(),
      ),
    );
    FunnelRunner(root).run();
    expect(reviewDirs().map(metaOf).map((x) => x.id), <String>[later]);
  });

  void waitingCopy(ReviewMeta m, String source) {
    const String later = 'r0000000000000000000000000000000f';
    final Directory copy = Directory('${root.path}/funnel/review/$later')
      ..createSync();
    File('${copy.path}/entry.md').writeAsStringSync(_entry('alpha'));
    File('${copy.path}/source.md').writeAsStringSync(source);
    File('${copy.path}/meta.json').writeAsStringSync(
      jsonEncode(
        ReviewMeta(
          id: later,
          slug: m.slug,
          title: m.title,
          source: m.source,
          piece: m.piece + 1,
          problems: const <FunnelProblem>[],
        ).toJson(),
      ),
    );
  }

  test('a fence followed by real text still counts as cut text', () {
    // Review F1: the recorded detail holds only the first cut line.
    inbox('batch.md', '${_entry('alpha')}\n```\nShall I go on?\n');
    FunnelRunner(root).run();
    final ReviewMeta m = metaOf(reviewDirs().single);
    waitingCopy(m, _entry('alpha'));
    FunnelRunner(root).run();
    expect(reviewDirs(), hasLength(2));
  });

  test('reconcile only redraws: doubles are left alone', () {
    // Review F2.
    inbox('batch.md', _entry('alpha'));
    FunnelRunner(root).run();
    waitingCopy(metaOf(reviewDirs().single), _entry('alpha'));
    FunnelRunner(root).run(approve: false, process: false);
    expect(reviewDirs(), hasLength(2));
  });

  test('the list shows the library, waiting and added counts', () {
    File('${root.path}/funnel/added.md')
      ..createSync(recursive: true)
      ..writeAsStringSync(
        '# Added through the funnel\n\nWords moved into the library by a '
        'tick: 280\n',
      );
    inbox('alpha.md', _entry('alpha'));
    inbox('beta.md', _entry('beta'));
    final FunnelReport first = FunnelRunner(root).run();
    expect(
      first.issues.single.body,
      contains('Library: 1 words · waiting: 2 · added through the funnel: 280'),
    );
    final FunnelReport r = FunnelRunner(root).run(
      issues: <IssueSnapshot>[
        IssueSnapshot(
          1,
          tickBody(first, <String>[idFor('alpha')]),
          ownerEdited: true,
        ),
      ],
    );
    expect(
      r.issues.single.body,
      contains('Library: 2 words · waiting: 1 · added through the funnel: 281'),
    );
    expect(
      File('${root.path}/funnel/added.md').readAsStringSync(),
      contains('tick: 281'),
    );
  });

  test('an identical re-upload of a waiting word is ignored', () {
    inbox('alpha.md', _entry('alpha'));
    FunnelRunner(root).run();
    final String first = idFor('alpha');
    inbox('again/alpha.md', _entry('alpha'));
    FunnelRunner(root).run();
    expect(reviewDirs().map(metaOf).map((m) => m.id), <String>[first]);
    expect(
      Directory(
        '${root.path}/funnel/inbox',
      ).listSync(recursive: true).whereType<File>(),
      isEmpty,
    );
  });

  test('a copy with chatter after versioning is kept, never dropped', () {
    // Review FUNNEL-001: the cut text must stay visible in source.md.
    inbox('library.md', '${_entry('library')}\nWant another word?\n');
    inbox('alpha.md', _entry('alpha'));
    FunnelRunner(root).run();
    inbox('again/alpha.md', '${_entry('alpha')}\nShall I go on?\n');
    FunnelRunner(root).run();
    final List<ReviewMeta> metas = reviewDirs().map(metaOf).toList();
    final ReviewMeta lib = metas.firstWhere((m) => m.slug == 'library');
    expect(
      lib.problems.map((p) => p.code),
      contains(ProblemCode.trimmedAfterVersioning),
    );
    final ReviewMeta alpha = metas.lastWhere((m) => m.slug == 'alpha');
    expect(
      File(
        '${root.path}/funnel/review/${alpha.id}/source.md',
      ).readAsStringSync(),
      contains('Shall I go on?'),
    );
  });

  test('an exact copy of a library word is ignored', () {
    inbox('library.md', _entry('library'));
    final FunnelReport r = FunnelRunner(root).run();
    expect(reviewDirs(), isEmpty);
    expect(r.issues, isEmpty);
  });

  group('discard', () {
    String discardBody(FunnelReport r, String id, {bool replace = false}) {
      String body = r.issues.map((i) => i.body).join('\n');
      body = body.replaceFirst('- [ ] discard $id', '- [x] discard $id');
      if (replace) {
        body = body.replaceFirst('- [ ] $id', '- [x] $id');
      }
      return body;
    }

    test('ticking discard throws the upload away, library untouched', () {
      final String libraryText = File(
        '${root.path}/library.md',
      ).readAsStringSync();
      inbox(
        'library.md',
        _entry('library').replaceFirst('From Latin.', 'New.'),
      );
      final FunnelReport first = FunnelRunner(root).run();
      final String id = idFor('library');
      expect(first.issues.single.body, contains('- [ ] discard $id · library'));
      final FunnelReport r = FunnelRunner(root).run(
        issues: <IssueSnapshot>[
          IssueSnapshot(1, discardBody(first, id), ownerEdited: true),
        ],
      );
      expect(r.discarded, <String>['library']);
      expect(r.approved, isEmpty);
      expect(reviewDirs(), isEmpty);
      expect(File('${root.path}/library.md').readAsStringSync(), libraryText);
    });

    test('replace and discard both ticked: discard wins', () {
      final String libraryText = File(
        '${root.path}/library.md',
      ).readAsStringSync();
      inbox(
        'library.md',
        _entry('library').replaceFirst('From Latin.', 'New.'),
      );
      final FunnelReport first = FunnelRunner(root).run();
      final String id = idFor('library');
      final FunnelReport r = FunnelRunner(root).run(
        issues: <IssueSnapshot>[
          IssueSnapshot(
            1,
            discardBody(first, id, replace: true),
            ownerEdited: true,
          ),
        ],
      );
      expect(r.discarded, <String>['library']);
      expect(r.approved, isEmpty);
      expect(File('${root.path}/library.md').readAsStringSync(), libraryText);
    });

    test('a library duplicate that needs fixing can still be discarded', () {
      // Review FUNNEL-003.
      final String broken = _entry('library')
          .replaceFirst('### definitions\n* **Elementary**: a library.\n\n', '')
          .replaceFirst('From Latin.', 'New.');
      inbox('library.md', broken);
      final FunnelReport first = FunnelRunner(root).run();
      final String id = idFor('library');
      expect(
        first.issues.single.body,
        contains('- $id · library · needs fixing'),
      );
      expect(first.issues.single.body, contains('- [ ] discard $id · library'));
      final FunnelReport r = FunnelRunner(root).run(
        issues: <IssueSnapshot>[
          IssueSnapshot(1, discardBody(first, id), ownerEdited: true),
        ],
      );
      expect(r.discarded, <String>['library']);
      expect(reviewDirs(), isEmpty);
    });

    test('a discard line typed by hand for a new word does nothing', () {
      inbox('alpha.md', _entry('alpha'));
      final FunnelReport first = FunnelRunner(root).run();
      final String id = idFor('alpha');
      expect(first.issues.single.body, isNot(contains('discard')));
      final String body =
          '${first.issues.single.body}- [x] discard $id · alpha\n';
      final FunnelReport r = FunnelRunner(
        root,
      ).run(issues: <IssueSnapshot>[IssueSnapshot(1, body, ownerEdited: true)]);
      expect(r.discarded, isEmpty);
      expect(reviewDirs(), hasLength(1));
    });

    test('a discard tick from someone else is not trusted', () {
      inbox(
        'library.md',
        _entry('library').replaceFirst('From Latin.', 'New.'),
      );
      final FunnelReport first = FunnelRunner(root).run();
      final String id = idFor('library');
      final FunnelReport r = FunnelRunner(root).run(
        issues: <IssueSnapshot>[
          IssueSnapshot(1, discardBody(first, id), ownerEdited: false),
        ],
      );
      expect(r.discarded, isEmpty);
      expect(reviewDirs(), hasLength(1));
    });
  });

  test('with the no-tick setting, new words go straight to the library; '
      'a copy of a library word still waits', () {
    File('${root.path}/funnel/settings.md')
      ..createSync(recursive: true)
      ..writeAsStringSync('Add new words without a tick: yes\n');
    // A changed copy of the library word (an exact one is dropped).
    inbox(
      'batch.md',
      '${_entry('alpha')}\n\n${_entry('library', related: '[[alpha]]')}',
    );
    final FunnelReport r = FunnelRunner(root).run();
    expect(r.approved, <String>['alpha']);
    expect(File('${root.path}/alpha.md').existsSync(), isTrue);
    expect(reviewDirs().map(metaOf).map((m) => m.slug), <String>['library']);
    expect(r.waiting.single.slug, 'library');
    expect(r.issues.single.body, startsWith(kIssueHeader));
    expect(r.issues.single.body, contains('- [ ] discard '));
  });

  test('with the no-tick setting, a word with words cut after it waits', () {
    File('${root.path}/funnel/settings.md')
      ..createSync(recursive: true)
      ..writeAsStringSync('Add new words without a tick: yes\n');
    inbox(
      'batch.md',
      '${_entry('alpha')}Use code with caution.\n\nandouille\n\n'
          'noun · /x/\n\netymology\n\nFrom French.\n',
    );
    final FunnelReport r = FunnelRunner(root).run();
    expect(r.approved, isEmpty);
    expect(File('${root.path}/alpha.md').existsSync(), isFalse);
    final Directory d = reviewDirs().single;
    expect(
      File('${d.path}/source.md').readAsStringSync(),
      contains('andouille'),
    );
  });

  test('without the setting, a new word waits for its tick', () {
    inbox('alpha.md', _entry('alpha'));
    final FunnelReport r = FunnelRunner(root).run();
    expect(r.approved, isEmpty);
    expect(File('${root.path}/alpha.md').existsSync(), isFalse);
    expect(r.issues.single.body, startsWith(kIssueHeaderTick));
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

  group('approval comes only from the owner', () {
    test('a tick in an issue last edited by someone else is not approved', () {
      inbox('alpha.md', _entry('alpha'));
      final FunnelReport first = FunnelRunner(root).run();
      final FunnelReport r = FunnelRunner(root).run(
        issues: <IssueSnapshot>[
          IssueSnapshot(1, tickBody(first, <String>[idFor('alpha')])),
        ],
      );
      expect(r.approved, isEmpty);
      expect(File('${root.path}/alpha.md').existsSync(), isFalse);
      expect(r.issues.single.body, contains('- [ ] ${idFor('alpha')}'));
    });

    Map<String, Object?> issue(
      int n,
      List<(String, bool)> editsNewestFirst, {
      String author = 'app/github-actions',
      String state = 'OPEN',
      String body = '',
    }) => <String, Object?>{
      'number': n,
      'body': body,
      'state': state,
      'author': <String, Object?>{'login': author},
      'edits': <Object?>[
        for (int i = 0; i < editsNewestFirst.length; i++)
          <String, Object?>{
            'at': DateTime.utc(2026, 11, 17, 10, 59 - i).toIso8601String(),
            'login': editsNewestFirst[i].$1,
            'bot': editsNewestFirst[i].$2,
          },
      ],
    };

    test('issue JSON: bot issues only; trusted when only the owner edited '
        'since the bot last wrote it', () {
      final List<IssueSnapshot> issues = issuesFromJson(
        <Object?>[
          issue(1, <(String, bool)>[
            ('gerard', false),
            ('github-actions', true),
          ]),
          issue(2, <(String, bool)>[
            ('gerard', false),
            ('mallory', false),
            ('github-actions', true),
          ]),
          issue(3, <(String, bool)>[('github-actions', true)]),
          issue(4, <(String, bool)>[('gerard', false)], author: 'mallory'),
          issue(5, <(String, bool)>[
            ('gerard', false),
            ('github-actions', true),
          ], state: 'CLOSED'),
        ],
        bot: 'app/github-actions',
        owner: 'gerard',
      );
      expect(issues.map((i) => i.number), <int>[1, 2, 3, 5]);
      expect(issues.map((i) => i.ownerEdited), <bool>[
        true,
        false,
        false,
        true,
      ]);
      expect(issues.map((i) => i.open), <bool>[true, true, true, false]);
      expect(
        issuesFromJson(
          <Object?>[
            issue(1, <(String, bool)>[('gerard', false)]),
          ],
          bot: 'app/github-actions',
          owner: null,
        ).single.ownerEdited,
        isFalse,
      );
    });

    test('edit order from GitHub does not matter; a cut-off history fails '
        'closed', () {
      final Map<String, Object?> oldestFirst = issue(1, <(String, bool)>[
        ('gerard', false),
        ('mallory', false),
        ('github-actions', true),
      ]);
      oldestFirst['edits'] = (oldestFirst['edits']! as List<Object?>).reversed
          .toList();
      expect(
        issuesFromJson(
          <Object?>[oldestFirst],
          bot: 'app/github-actions',
          owner: 'gerard',
        ).single.ownerEdited,
        isFalse,
      );
      final Map<String, Object?> cut = issue(2, <(String, bool)>[
        ('gerard', false),
      ])..['editsComplete'] = false;
      expect(
        issuesFromJson(
          <Object?>[cut],
          bot: 'app/github-actions',
          owner: 'gerard',
        ).single.ownerEdited,
        isFalse,
      );
    });

    test('a gap in a long history never hides a non-owner edit', () {
      // 50 newest by the owner, then (gap) an older end that starts with a
      // bot write: the bot is not proof that nobody else edited.
      final List<(String, bool)> edits = <(String, bool)>[
        for (int i = 0; i < 50; i++) ('gerard', false),
        ('github-actions', true),
        for (int i = 0; i < 49; i++) ('gerard', false),
      ];
      final Map<String, Object?> cut = issue(1, edits)
        ..['editsComplete'] = false;
      expect(
        issuesFromJson(
          <Object?>[cut],
          bot: 'app/github-actions',
          owner: 'gerard',
        ).single.ownerEdited,
        isFalse,
      );
      // The same bot write inside the newest 50 is a real boundary.
      final Map<String, Object?> near = issue(2, <(String, bool)>[
        ('gerard', false),
        ('github-actions', true),
        for (int i = 0; i < 98; i++) ('mallory', false),
      ])..['editsComplete'] = false;
      expect(
        issuesFromJson(
          <Object?>[near],
          bot: 'app/github-actions',
          owner: 'gerard',
        ).single.ownerEdited,
        isTrue,
      );
    });

    test('only the funnel bot resets the history, not any bot', () {
      final List<IssueSnapshot> issues = issuesFromJson(
        <Object?>[
          issue(1, <(String, bool)>[
            ('gerard', false),
            ('other-app', true), // another bot: not the funnel
            ('mallory', false),
            ('github-actions', true),
          ]),
        ],
        bot: 'app/github-actions',
        owner: 'gerard',
      );
      expect(issues.single.ownerEdited, isFalse);
    });

    test('the owner ticking B never approves A ticked by someone else', () {
      inbox('alpha.md', _entry('alpha'));
      inbox('beta.md', _entry('beta'));
      final FunnelReport first = FunnelRunner(root).run();
      final String body = tickBody(first, <String>[
        idFor('alpha'),
        idFor('beta'),
      ]);
      final List<IssueSnapshot> issues = issuesFromJson(
        <Object?>[
          issue(1, <(String, bool)>[
            ('gerard', false), // ticks beta
            ('mallory', false), // ticked alpha
            ('github-actions', true),
          ], body: body),
        ],
        bot: 'app/github-actions',
        owner: 'gerard',
      );
      final IssueSnapshot? event = eventFromJson(
        <String, Object?>{
          'sender': <String, Object?>{'login': 'gerard'},
          'issue': <String, Object?>{
            'number': 1,
            'body': body,
            'updated_at': '2026-11-17T10:59:00Z',
          },
        },
        issues,
        owner: 'gerard',
      );
      final FunnelReport r = FunnelRunner(
        root,
      ).run(issues: issues, event: event);
      expect(r.approved, isEmpty);
    });

    test('a queued owner tick still counts after its issue was closed', () {
      inbox('alpha.md', _entry('alpha'));
      final FunnelReport first = FunnelRunner(root).run();
      final String body = tickBody(first, <String>[idFor('alpha')]);
      final List<IssueSnapshot> issues = issuesFromJson(
        <Object?>[
          issue(2, <(String, bool)>[
            ('github-actions', true), // closed by a later run
            ('gerard', false),
            ('github-actions', true),
          ], state: 'CLOSED'),
        ],
        bot: 'app/github-actions',
        owner: 'gerard',
      );
      final IssueSnapshot? event = eventFromJson(
        <String, Object?>{
          'sender': <String, Object?>{'login': 'gerard'},
          'issue': <String, Object?>{
            'number': 2,
            'body': body,
            'updated_at': '2026-11-17T10:58:00Z',
          },
        },
        issues,
        owner: 'gerard',
      );
      expect(event?.ownerEdited, isTrue);
      FunnelRunner(root).run(issues: issues, event: event);
      expect(File('${root.path}/alpha.md').existsSync(), isTrue);
    });

    test('an event from someone else is not trusted', () {
      final List<IssueSnapshot> issues = issuesFromJson(
        <Object?>[
          issue(1, <(String, bool)>[('mallory', false)]),
        ],
        bot: 'app/github-actions',
        owner: 'gerard',
      );
      expect(
        eventFromJson(
          <String, Object?>{
            'sender': <String, Object?>{'login': 'mallory'},
            'issue': <String, Object?>{
              'number': 1,
              'body': '',
              'updated_at': '2026-11-17T10:59:00Z',
            },
          },
          issues,
          owner: 'gerard',
        ),
        isNull,
      );
    });
  });

  test('words cut after versioning stay reported across runs', () {
    // Client 26 Nov layout: plain-text entries after the last entry's
    // versioning, outside the AI's code box.
    inbox(
      'batch.md',
      '${_entry('alpha')}Use code with caution.\n\nandouille\n\n'
          'noun · /x/\n\netymology\n\nFrom French.\n\nkvell\n\nverb · /x/\n\n'
          'etymology\n\nFrom Yiddish.\n',
    );
    for (int run = 0; run < 2; run++) {
      final FunnelReport r = FunnelRunner(root).run();
      final ReviewMeta m = metaOf(reviewDirs().single);
      expect(
        m.problems
            .singleWhere((p) => p.code == ProblemCode.wordsCutAfterVersioning)
            .detail,
        'andouille, kvell',
        reason: 'run $run',
      );
      expect(
        r.issues.single.body,
        contains('· alpha · 2 more words after it were cut'),
        reason: 'run $run',
      );
    }
  });

  test('the inbox placeholder stays, so the folder never disappears', () {
    // Git drops empty folders: without it the client finds no funnel/inbox.
    inbox('.gitkeep', '');
    inbox('alpha.md', _entry('alpha'));
    final FunnelReport r = FunnelRunner(root).run();
    expect(r.processed, <String>['alpha']);
    expect(r.ignored, isEmpty);
    expect(File('${root.path}/funnel/inbox/.gitkeep').existsSync(), isTrue);
    expect(File('${root.path}/funnel/inbox/alpha.md').existsSync(), isFalse);
  });

  test('a file that is not text is skipped; the rest still runs', () {
    inbox('alpha.md', _entry('alpha'));
    File(
      '${root.path}/funnel/inbox/bad.md',
    ).writeAsBytesSync(<int>[0xff, 0xfe, 0x00, 0xc3]);
    final FunnelReport r = FunnelRunner(root).run();
    expect(r.processed, <String>['alpha']);
    expect(r.ignored.single, contains('bad.md'));
  });

  group('fixing a word in funnel/review', () {
    String blockedAlpha() =>
        _entry('alpha').replaceFirst(RegExp(r'### definitions\n[^\n]*\n'), '');

    test('a blocked word fixed in entry.md becomes tickable', () {
      inbox('alpha.md', blockedAlpha());
      final FunnelReport first = FunnelRunner(root).run();
      final String id = idFor('alpha');
      expect(first.issues.single.body, contains('needs fixing'));
      File(
        '${root.path}/funnel/review/$id/entry.md',
      ).writeAsStringSync(_entry('alpha'));
      final FunnelReport r = FunnelRunner(root).run(
        issues: <IssueSnapshot>[IssueSnapshot(1, first.issues.single.body)],
      );
      expect(r.issues.single.body, contains('- [ ] $id · alpha'));
      expect(reviewDirs().map(metaOf).single.blocking, isFalse);
    });

    test('a good word broken in entry.md loses its box', () {
      inbox('alpha.md', _entry('alpha'));
      final FunnelReport first = FunnelRunner(root).run();
      final String id = idFor('alpha');
      File(
        '${root.path}/funnel/review/$id/entry.md',
      ).writeAsStringSync(blockedAlpha());
      final FunnelReport r = FunnelRunner(root).run(
        issues: <IssueSnapshot>[IssueSnapshot(1, first.issues.single.body)],
      );
      expect(r.issues.single.body, contains('- $id · alpha · needs fixing'));
    });
  });

  test('words from one bulk file keep their names and both approve', () {
    inbox('batch.md', '${_entry('alpha')}\n\n${_entry('beta')}');
    FunnelRunner(root).run();
    final FunnelReport second = FunnelRunner(root).run(); // re-check pass
    expect(reviewDirs().map(metaOf).map((m) => m.slug).toSet(), <String>{
      'alpha',
      'beta',
    });
    final String body = tickBody(second, <String>[
      idFor('alpha'),
      idFor('beta'),
    ]);
    final FunnelReport r = FunnelRunner(
      root,
    ).run(issues: <IssueSnapshot>[IssueSnapshot(1, body, ownerEdited: true)]);
    expect(r.approved.toSet(), <String>{'alpha', 'beta'});
    expect(File('${root.path}/alpha.md').existsSync(), isTrue);
    expect(File('${root.path}/beta.md').existsSync(), isTrue);
  });

  test(
    'chatter added to entry.md after versioning never reaches the library',
    () {
      inbox('alpha.md', _entry('alpha'));
      final FunnelReport first = FunnelRunner(root).run();
      final String id = idFor('alpha');
      final File entry = File('${root.path}/funnel/review/$id/entry.md');
      entry.writeAsStringSync(
        '${entry.readAsStringSync()}\nShall I write more?\n',
      );
      final FunnelReport r = FunnelRunner(root).run(
        issues: <IssueSnapshot>[
          IssueSnapshot(1, tickBody(first, <String>[id]), ownerEdited: true),
        ],
      );
      expect(r.approved, <String>['alpha']);
      expect(
        File('${root.path}/alpha.md').readAsStringSync(),
        isNot(contains('Shall I')),
      );
    },
  );

  test('chatter added in review is reported on the list', () {
    inbox('alpha.md', _entry('alpha'));
    FunnelRunner(root).run();
    final String id = idFor('alpha');
    final File entry = File('${root.path}/funnel/review/$id/entry.md');
    entry.writeAsStringSync(
      '${entry.readAsStringSync()}\nShall I write more?\n',
    );
    FunnelRunner(root).run();
    expect(
      reviewDirs().map(metaOf).single.problems.map((p) => p.code.name),
      contains('trimmedAfterVersioning'),
    );
  });

  group('links are never followed', () {
    late Directory outside;
    setUp(() {
      outside = Directory.systemTemp.createTempSync('outside');
      File('${outside.path}/secret').writeAsStringSync('TOKEN=abc123');
    });
    tearDown(() => outside.deleteSync(recursive: true));

    bool leaked() =>
        Directory('${root.path}/funnel').existsSync() &&
        Directory('${root.path}/funnel')
            .listSync(recursive: true, followLinks: false)
            .whereType<File>()
            .any((f) => f.readAsStringSync().contains('abc123'));

    test('a file or folder link in the inbox is ignored, not read', () {
      Directory('${root.path}/funnel/inbox').createSync(recursive: true);
      Link(
        '${root.path}/funnel/inbox/leak',
      ).createSync('${outside.path}/secret');
      Link('${root.path}/funnel/inbox/dir').createSync(outside.path);
      final FunnelReport r = FunnelRunner(root).run();
      expect(r.processed, isEmpty);
      expect(r.ignored.join(' '), allOf(contains('leak'), contains('dir')));
      expect(leaked(), isFalse);
    });

    test('a review entry.md that is a link is skipped', () {
      inbox('alpha.md', _entry('alpha'));
      final FunnelReport first = FunnelRunner(root).run();
      final String id = idFor('alpha');
      final File entry = File('${root.path}/funnel/review/$id/entry.md');
      entry.deleteSync();
      Link(entry.path).createSync('${outside.path}/secret');
      final FunnelReport r = FunnelRunner(root).run(
        issues: <IssueSnapshot>[
          IssueSnapshot(1, tickBody(first, <String>[id]), ownerEdited: true),
        ],
      );
      expect(r.approved, isEmpty);
      expect(File('${root.path}/alpha.md').existsSync(), isFalse);
      expect(r.issues, isEmpty);
    });
  });
}
