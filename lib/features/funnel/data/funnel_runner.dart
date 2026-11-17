// Runs the word funnel on a checkout of the repo: approves ticked words,
// processes the inbox, then redraws the review list, SUMMARY.md and
// next-words.md. Every step is derived from the files and the issue text, so
// running it twice changes nothing. GitHub itself is driven by the workflow;
// this only returns what the issues should say.

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:lexomasticon/core/markdown/entry_parser.dart';
import 'package:lexomasticon/features/corpus/data/corpus_discovery.dart';
import 'package:lexomasticon/features/corpus/domain/corpus_index.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/funnel/domain/funnel_checks.dart';
import 'package:lexomasticon/features/funnel/domain/next_words.dart';
import 'package:lexomasticon/features/funnel/domain/review_list.dart';

/// One open review issue as GitHub has it now.
class IssueSnapshot {
  const IssueSnapshot(this.number, this.body, {this.ownerEdited = false});

  final int number;
  final String body;

  /// The owner made the last edit to [body], so its ticks are the owner's.
  /// Otherwise the body only says which issues are ours.
  final bool ownerEdited;
}

/// Open review issues from the workflow's JSON (`number`, `body`,
/// `author.login`, `editor.login`): only those [bot] created count, and their
/// ticks only when [owner] made the last edit.
List<IssueSnapshot> issuesFromJson(
  Object? json, {
  required String bot,
  required String? owner,
}) => <IssueSnapshot>[
  if (json is List<Object?>)
    for (final Object? o in json)
      if (o case {
        'number': final int n,
        'body': final String b,
        'author': {'login': final String who},
      } when who == bot)
        IssueSnapshot(
          n,
          b,
          ownerEdited:
              owner != null &&
              o['editor'] is Map<Object?, Object?> &&
              (o['editor']! as Map<Object?, Object?>)['login'] == owner,
        ),
];

/// What one review issue should become. [number] null = create it.
class IssuePlan {
  const IssuePlan(this.number, this.title, this.body);

  final int? number;
  final String title;
  final String body;

  Map<String, Object?> toJson() => <String, Object?>{
    'number': number,
    'title': title,
    'body': body,
  };
}

class FunnelReport {
  /// Words moved into the library, words added for review, and refusals
  /// (`title: reason`).
  final List<String> approved = <String>[];
  final List<String> processed = <String>[];
  final List<String> refused = <String>[];

  /// Inbox files left alone (not Markdown, unreadable).
  final List<String> ignored = <String>[];
  List<IssuePlan> issues = <IssuePlan>[];
  List<int> close = <int>[];
}

class _Item {
  const _Item(this.meta, this.dir, this.text);

  final ReviewMeta meta;
  final Directory dir;
  final String text;
}

class FunnelRunner {
  FunnelRunner(this.root, {Random? rng, this.dryRun = false})
    : _rng = rng ?? Random.secure();

  final Directory root;
  final bool dryRun;
  final Random _rng;

  String get _funnel => '${root.path}/funnel';

  String get _settings => _readOr('$_funnel/settings.md', '');

  /// Names that keep their capital (`Names:` in settings).
  List<String> get _names => namesFromSettings(_settings);

  /// [issues]: the open review issues (bot-created, labelled); [event]: the
  /// body from the owner's edit that triggered this run, if any. With
  /// [approve] / [process] off, the run only redraws (reconcile).
  FunnelReport run({
    List<IssueSnapshot> issues = const <IssueSnapshot>[],
    IssueSnapshot? event,
    bool approve = true,
    bool process = true,
  }) {
    final FunnelReport report = FunnelReport();
    final List<Entry> library = _library();
    final Map<String, _Item> review = _loadReview();

    final Set<int> ours = <int>{for (final i in issues) i.number};
    final Set<String> ticked = !approve
        ? const <String>{}
        : <String>{
            for (final IssueSnapshot i in issues)
              if (i.ownerEdited) ...tickedIds(i.body),
            if (event != null && ours.contains(event.number))
              ...tickedIds(event.body),
          };
    for (final String id in ticked) {
      final _Item? item = review[id];
      if (item == null) {
        continue;
      }
      final String? why = _approve(item, library, review);
      if (why == null) {
        review.remove(id);
        report.approved.add(item.meta.slug);
      } else {
        report.refused.add('${item.meta.title}: $why');
      }
    }

    if (process) {
      _process(library, review, report);
    }

    _recheck(library, review);

    final List<ReviewMeta> waiting = <ReviewMeta>[
      for (final _Item i in review.values) i.meta,
    ]..sort(_bySource);
    // Every tick was consumed above (approved or refused), so the redrawn
    // list starts unticked. A tick made while this run works arrives as the
    // next run's event body, which is read in addition to the issue text.
    final List<String> bodies = packIssueBodies(waiting, const <String>{});
    final List<int> numbers = ours.toList()..sort();
    report.issues = <IssuePlan>[
      for (int i = 0; i < bodies.length; i++)
        IssuePlan(
          i < numbers.length ? numbers[i] : null,
          bodies.length == 1
              ? 'Funnel review'
              : 'Funnel review ${i + 1} of ${bodies.length}',
          bodies[i],
        ),
    ];
    report.close = numbers.skip(bodies.length).toList();

    final Set<String> known = <String>{
      for (final Entry e in library) ...<String>{e.id, e.title},
      for (final _Item i in review.values) ...<String>{
        i.meta.slug,
        i.meta.title,
      },
    }.map(normalizeKey).toSet();
    final List<String> next = nextWords(
      <Entry>[
        ...library,
        for (final _Item i in review.values)
          parseEntry(i.text, fileName: '${i.meta.slug}.md'),
      ],
      known.contains,
      nextListLimit(_settings),
    );
    _write('$_funnel/next-words.md', nextWordsMarkdown(next));
    _write('$_funnel/review/SUMMARY.md', reviewSummary(waiting));
    return report;
  }

  List<Entry> _library() {
    final List<Entry> out = <Entry>[];
    discoverCorpus(root).included.forEach((String slug, File f) {
      out.add(
        parseEntry(_readOr(f.path, ''), fileName: f.uri.pathSegments.last),
      );
    });
    return out;
  }

  Map<String, _Item> _loadReview() {
    final Directory dir = Directory('$_funnel/review');
    final Map<String, _Item> out = <String, _Item>{};
    if (!dir.existsSync()) {
      return out;
    }
    for (final Directory d
        in dir.listSync(followLinks: false).whereType<Directory>()) {
      final String id = d.uri.pathSegments.where((s) => s.isNotEmpty).last;
      final File meta = File('${d.path}/meta.json');
      final File entry = File('${d.path}/entry.md');
      if (!isReviewId(id) ||
          !meta.existsSync() ||
          !entry.existsSync() ||
          FileSystemEntity.isLinkSync(meta.path) ||
          FileSystemEntity.isLinkSync(entry.path)) {
        continue; // Links are never followed: they could point anywhere.
      }
      try {
        final ReviewMeta m = ReviewMeta.fromJson(
          (jsonDecode(meta.readAsStringSync()) as Map<Object?, Object?>)
              .cast<String, Object?>(),
        );
        if (m.id == id) {
          out[id] = _Item(m, d, entry.readAsStringSync());
        }
      } on Object {
        continue; // A damaged folder is skipped, never trusted.
      }
    }
    return out;
  }

  /// Moves [item] into the library; returns why not, or null when done.
  String? _approve(_Item item, List<Entry> library, Map<String, _Item> review) {
    final String slug = item.meta.slug;
    if (!isSafeSlug(slug)) {
      return 'unsafe file name';
    }
    final Map<String, String> others = <String, String>{
      for (final _Item i in review.values)
        if (i.meta.id != item.meta.id) i.meta.slug: i.meta.id,
    };
    final CheckedPiece check = checkBatch(<Submission>[
      Submission('funnel/review/$slug.md', 0, item.text),
    ], FunnelKeys(library: library, review: others, names: _names)).single;
    if (check.blocking || check.slug != slug) {
      return 'needs fixing (${check.problems.where((p) => p.blocking).join('; ')})';
    }
    final File dest = File('${root.path}/$slug.md');
    if (dest.parent.absolute.path != root.absolute.path) {
      return 'unsafe file name';
    }
    final Set<String> rootNames = <String>{
      for (final File f in root.listSync().whereType<File>())
        f.uri.pathSegments.last.toLowerCase(),
    };
    if (rootNames.contains('$slug.md'.toLowerCase())) {
      return 'a file called $slug.md is already in the library';
    }
    if (!dryRun) {
      dest.createSync(exclusive: true);
      // The checked text: anything after versioning never reaches the library.
      dest.writeAsStringSync(check.text);
      item.dir.deleteSync(recursive: true);
    }
    library.add(check.entry);
    return null;
  }

  void _process(
    List<Entry> library,
    Map<String, _Item> review,
    FunnelReport report,
  ) {
    final Directory inbox = Directory('$_funnel/inbox');
    if (!inbox.existsSync()) {
      return;
    }
    final List<FileSystemEntity> all = inbox.listSync(
      recursive: true,
      followLinks: false,
    );
    // Links are never read: one could point at the runner's secrets.
    for (final Link l in all.whereType<Link>()) {
      report.ignored.add('${l.path.substring(root.path.length + 1)} (a link)');
    }
    final List<File> files =
        all
            .whereType<File>()
            .where((f) => !f.uri.pathSegments.last.startsWith('.'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    final List<Submission> batch = <Submission>[];
    final List<File> taken = <File>[];
    for (final File f in files) {
      final String rel = f.path.substring(root.path.length + 1);
      final String name = f.uri.pathSegments.last;
      if (name.contains('.') && !kMarkdownExtension.hasMatch(name)) {
        report.ignored.add('$rel (not a Markdown file)');
        continue;
      }
      final String content;
      try {
        content = f.readAsStringSync();
      } on FileSystemException {
        report.ignored.add('$rel (could not be read as text)');
        continue;
      }
      batch.addAll(splitSubmission(rel, content));
      taken.add(f);
    }
    final List<CheckedPiece> checked = checkBatch(
      batch,
      FunnelKeys(
        library: library,
        names: _names,
        review: <String, String>{
          for (final _Item i in review.values) ...<String, String>{
            i.meta.slug: i.meta.id,
            i.meta.title: i.meta.id,
          },
        },
      ),
    );
    for (final CheckedPiece p in checked) {
      String id = generateReviewId(_rng);
      while (review.containsKey(id) ||
          Directory('$_funnel/review/$id').existsSync()) {
        id = generateReviewId(_rng);
      }
      final ReviewMeta meta = ReviewMeta(
        id: id,
        slug: p.slug,
        title: p.entry.title,
        source: p.submission.source,
        piece: p.submission.piece,
        problems: p.problems,
      );
      final Directory dir = Directory('$_funnel/review/$id');
      if (!dryRun) {
        dir.createSync(recursive: true);
        File('${dir.path}/entry.md').writeAsStringSync(p.text);
        File('${dir.path}/source.md').writeAsStringSync(p.submission.text);
        File('${dir.path}/meta.json').writeAsStringSync(
          const JsonEncoder.withIndent('  ').convert(meta.toJson()),
        );
      }
      review[id] = _Item(meta, dir, p.text);
      report.processed.add(p.slug);
    }
    // Inbox files go only after every review copy is written.
    if (!dryRun) {
      for (final File f in taken) {
        f.deleteSync();
      }
    }
  }

  /// Re-checks every waiting word from its entry.md, so a fix (or a slip)
  /// made in funnel/review shows on the list. The id, source and piece stay;
  /// the versioning-trim note from the first check is kept.
  void _recheck(List<Entry> library, Map<String, _Item> review) {
    for (final _Item item in review.values.toList()) {
      final ReviewMeta old = item.meta;
      // Named as approval names it (by its slug), so bulk pieces keep theirs.
      final CheckedPiece p = checkBatch(
        <Submission>[Submission('funnel/review/${old.slug}.md', 0, item.text)],
        FunnelKeys(
          library: library,
          names: _names,
          review: <String, String>{
            for (final _Item i in review.values)
              if (i.meta.id != old.id) i.meta.slug: i.meta.id,
          },
        ),
      ).single;
      final ReviewMeta meta = ReviewMeta(
        id: old.id,
        slug: p.slug,
        title: p.entry.title,
        source: old.source,
        piece: old.piece,
        problems: <FunnelProblem>[
          // The upload's trim note stays unless this check found new text.
          if (p.removed.isEmpty)
            ...old.problems.where(
              (x) => x.code == ProblemCode.trimmedAfterVersioning,
            ),
          ...p.problems,
        ],
      );
      final String json = const JsonEncoder.withIndent(
        '  ',
      ).convert(meta.toJson());
      if (!dryRun &&
          json != const JsonEncoder.withIndent('  ').convert(old.toJson())) {
        File('${item.dir.path}/meta.json').writeAsStringSync(json);
      }
      review[old.id] = _Item(meta, item.dir, item.text);
    }
  }

  String _readOr(String path, String fallback) {
    try {
      return File(path).readAsStringSync();
    } on FileSystemException {
      return fallback;
    }
  }

  void _write(String path, String text) {
    if (dryRun) {
      return;
    }
    File(path)
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(text);
  }
}

int _bySource(ReviewMeta a, ReviewMeta b) {
  final int s = a.source.compareTo(b.source);
  return s != 0 ? s : a.piece.compareTo(b.piece);
}
