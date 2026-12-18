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
import 'package:lexomasticon/features/corpus/domain/versioning_trim.dart';
import 'package:lexomasticon/features/funnel/domain/funnel_checks.dart';
import 'package:lexomasticon/features/funnel/domain/library_words.dart';
import 'package:lexomasticon/features/funnel/domain/next_words.dart';
import 'package:lexomasticon/features/funnel/domain/review_list.dart';

/// One review issue as GitHub has it now.
class IssueSnapshot {
  const IssueSnapshot(
    this.number,
    this.body, {
    this.ownerEdited = false,
    this.open = true,
    this.edits = const <IssueEdit>[],
    this.editsComplete = true,
  });

  final int number;
  final String body;

  /// Only the owner has edited [body] since the bot last wrote it, so its
  /// ticks are the owner's. Otherwise the body only says which issues are
  /// ours, and its ticks are dropped.
  final bool ownerEdited;

  /// Closed issues are kept only so a queued owner edit to one still counts.
  final bool open;

  /// Who changed the body, newest first.
  final List<IssueEdit> edits;

  /// False when GitHub has older edits than [edits] holds.
  final bool editsComplete;
}

/// How many edits the workflow fetches from each end of an issue's history
/// (`userContentEdits(first:50)` and `(last:50)` in funnel.yml).
const int kEditWindow = 50;

/// One change to an issue body (GraphQL `userContentEdits`).
typedef IssueEdit = ({DateTime at, String? login, bool bot});

/// True when every edit after the bot's last write (up to [until]) was made
/// by [owner], and there was at least one. Fails closed on anything else.
bool _ownerOnly(
  List<IssueEdit> edits,
  String? owner, {
  DateTime? until,
  bool complete = true,
}) {
  if (owner == null) {
    return false;
  }
  bool boundary = false;
  final List<IssueEdit> since = <IssueEdit>[];
  // A cut history has a gap: only the newest window is one unbroken run,
  // so a bot write further back proves nothing.
  for (final IssueEdit e in complete ? edits : edits.take(kEditWindow)) {
    // A few seconds' grace: the event and the edit record are stamped apart.
    if (until != null && e.at.isAfter(until.add(const Duration(seconds: 5)))) {
      continue;
    }
    if (e.bot) {
      boundary = true;
      break;
    }
    since.add(e);
  }
  // The bot's last write must be in view unless the history is all here.
  return (boundary || complete) &&
      since.isNotEmpty &&
      since.every((e) => e.login == owner);
}

/// [botLogin]: only this bot's edits count as the funnel's own writes; any
/// other bot is treated like any other non-owner editor.
List<IssueEdit> _edits(Object? json, String botLogin) {
  final List<IssueEdit> out = <IssueEdit>[];
  if (json is! List<Object?>) {
    return out;
  }
  for (final Object? e in json) {
    if (e case {'at': final String at, 'bot': final bool bot}) {
      final DateTime? stamp = DateTime.tryParse(at);
      final Object? login = e['login'];
      if (stamp != null) {
        out.add((
          at: stamp,
          login: login is String ? login : null,
          bot: bot && login == botLogin,
        ));
      }
    }
  }
  // Newest first, whatever order GitHub sent them in.
  return out..sort((a, b) => b.at.compareTo(a.at));
}

/// Review issues from the workflow's JSON (`number`, `body`, `state`,
/// `author.login`, `edits` newest first): only those [bot] created count.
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
          open: o['state'] != 'CLOSED',
          edits: _edits(o['edits'], bot.replaceFirst('app/', '')),
          editsComplete: o['editsComplete'] != false,
          ownerEdited: _ownerOnly(
            _edits(o['edits'], bot.replaceFirst('app/', '')),
            owner,
            complete: o['editsComplete'] != false,
          ),
        ),
];

/// The edited issue from an `issues` event payload, when [owner] sent it and
/// the issue is one of [issues] (open or closed). Its ticks count only if
/// the owner was the only editor since the bot last wrote the issue.
IssueSnapshot? eventFromJson(
  Object? payload,
  List<IssueSnapshot> issues, {
  required String? owner,
}) {
  if (payload case {
    'sender': {'login': final String who},
    'issue': {
      'number': final int n,
      'body': final String b,
      'updated_at': final String at,
    },
  } when owner != null && who == owner) {
    final DateTime? stamp = DateTime.tryParse(at);
    for (final IssueSnapshot i in issues) {
      if (i.number == n) {
        return IssueSnapshot(
          n,
          b,
          open: i.open,
          ownerEdited:
              stamp != null &&
              _ownerOnly(
                i.edits,
                owner,
                until: stamp,
                complete: i.editsComplete,
              ),
        );
      }
    }
  }
  return null;
}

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

  /// Library duplicates thrown away by a ticked discard line.
  final List<String> discarded = <String>[];

  /// Uploads dropped as double saves: an exact copy of a waiting or library
  /// word, or an older copy of a word in the same upload.
  final List<String> dropped = <String>[];

  /// Inbox files left alone (not Markdown, unreadable).
  final List<String> ignored = <String>[];
  List<IssuePlan> issues = <IssuePlan>[];
  List<int> close = <int>[];

  /// What is still on the review list after the run.
  List<ReviewMeta> waiting = <ReviewMeta>[];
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

    final Set<int> ours = <int>{
      for (final i in issues)
        if (i.open) i.number,
    };
    final bool eventIsOurs =
        event != null && issues.any((i) => i.number == event.number);
    Set<String> owned(Set<String> Function(String) read) => !approve
        ? const <String>{}
        : <String>{
            for (final IssueSnapshot i in issues)
              if (i.open && i.ownerEdited) ...read(i.body),
            if (eventIsOurs && event.ownerEdited) ...read(event.body),
          };
    // Discard first, so a word ticked both ways is thrown away, never
    // replaced. Only lines the funnel drew count: library duplicates.
    final Set<String> discard = owned(discardedIds);
    for (final String id in discard) {
      final _Item? item = review[id];
      if (item == null || !isLibraryDuplicate(item.meta)) {
        continue;
      }
      if (!dryRun) {
        item.dir.deleteSync(recursive: true);
      }
      review.remove(id);
      report.discarded.add(item.meta.slug);
    }
    final Set<String> ticked = owned(tickedIds);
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
    if (process) {
      _oneCopyPerFile(review, report);
    }
    if (process && approve && autoAddFromSettings(_settings)) {
      _autoAdd(library, review, report);
    }

    _recheck(library, review);

    final List<ReviewMeta> waiting = <ReviewMeta>[
      for (final _Item i in review.values) i.meta,
    ]..sort(_bySource);
    report.waiting = waiting;
    // Every tick was consumed above (approved or refused), so the redrawn
    // list starts unticked. A tick made while this run works arrives as the
    // next run's event body, which is read in addition to the issue text.
    final int added =
        addedCount(_readOr('$_funnel/added.md', '')) + report.approved.length;
    if (report.approved.isNotEmpty) {
      _write('$_funnel/added.md', addedMarkdown(added));
    }
    final List<String> bodies = packIssueBodies(
      waiting,
      const <String>{},
      header: autoAddFromSettings(_settings) ? kIssueHeader : kIssueHeaderTick,
      stats: issueStats(
        library: library.length,
        waiting: waiting.length,
        added: added,
      ),
    );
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
    _write('$_funnel/library-words.md', libraryWordsMarkdown(library));
    _write('$_funnel/review/SUMMARY.md', reviewSummary(waiting));
    return report;
  }

  List<Entry> _library() {
    final List<Entry> out = <Entry>[];
    discoverCorpus(root).included.forEach((String slug, File f) {
      final Entry e = parseEntry(
        _readOr(f.path, ''),
        fileName: f.uri.pathSegments.last,
      );
      _fileOf[e] = f;
      out.add(e);
    });
    return out;
  }

  static Set<String> _keys(Entry e) => <String>{
    normalizeKey(e.id),
    normalizeKey(e.title),
  };

  /// The root file each library entry was read from (by identity).
  final Map<Entry, File> _fileOf = Map<Entry, File>.identity();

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
    final Set<String> keys = _keys(check.entry);
    final List<Entry> matches = <Entry>[
      for (final Entry e in library)
        if (_fileOf[e] != null && _keys(e).any(keys.contains)) e,
    ];
    if (matches.isNotEmpty) {
      // A newer version of a library word replaces it (client 29 Nov), but
      // only when its line said so and exactly one file is that word. The
      // file keeps its name, so links to it still work.
      if (!item.meta.problems.any(
        (FunnelProblem p) => p.code == ProblemCode.duplicateOfLibrary,
      )) {
        return 'already in the library; its line now says so, tick it again '
            'to replace it';
      }
      if (matches.length > 1) {
        return 'more than one library file is this word: '
            '${matches.map((Entry e) => _fileOf[e]!.uri.pathSegments.last).join(', ')}';
      }
      final Entry old = matches.single;
      final File target = _fileOf[old]!;
      if (!dryRun) {
        target.writeAsStringSync(check.text);
        item.dir.deleteSync(recursive: true);
      }
      final Entry now = parseEntry(
        check.text,
        fileName: target.uri.pathSegments.last,
      );
      library
        ..remove(old)
        ..add(now);
      _fileOf[now] = target;
      return null;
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
    _fileOf[check.entry] = dest;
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
      } on Exception {
        // Unreadable or not UTF-8 (a FormatException): skip it, keep going.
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
    for (final CheckedPiece p in _newest(checked, library, review, report)) {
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

  /// New words go straight into the library, no tick (client 9 Dec). A
  /// word that needs fixing stays on the list; so does a copy of a library
  /// word (for the author's replace or discard tick) and a word with more
  /// words cut after it.
  void _autoAdd(
    List<Entry> library,
    Map<String, _Item> review,
    FunnelReport report,
  ) {
    final List<_Item> items = review.values.toList()
      ..sort((a, b) => _bySource(a.meta, b.meta));
    for (final _Item item in items) {
      // Words cut after its versioning would vanish with the folder: they
      // stay on the list until the author re-uploads them.
      if (item.meta.blocking ||
          isLibraryDuplicate(item.meta) ||
          item.meta.problems.any(
            (FunnelProblem p) => p.code == ProblemCode.wordsCutAfterVersioning,
          )) {
        continue;
      }
      if (_approve(item, library, review) == null) {
        review.remove(item.meta.id);
        report.approved.add(item.meta.slug);
      }
    }
  }

  /// Words already waiting twice from one uploaded file (uploads made before
  /// the double-save rule): the later copy stays, as [_newest] would have
  /// kept it. A copy with text cut after its versioning is never dropped.
  void _oneCopyPerFile(Map<String, _Item> review, FunnelReport report) {
    final List<_Item> items = review.values.toList()
      ..sort((a, b) => b.meta.piece.compareTo(a.meta.piece));
    final Set<String> seen = <String>{};
    for (final _Item i in items) {
      final Set<String> keys = <String>{
        '${i.meta.source}\u0000${normalizeKey(i.meta.slug)}',
        '${i.meta.source}\u0000${normalizeKey(i.meta.title)}',
      };
      // The meta keeps only the first cut line; judge the whole upload.
      final bool cut =
          i.meta.problems.any(
            (FunnelProblem x) => x.code == ProblemCode.wordsCutAfterVersioning,
          ) ||
          _isText(
            trimAfterVersioning(_readOr('${i.dir.path}/source.md', '')).removed,
          );
      if (!cut && keys.any(seen.contains)) {
        if (!dryRun) {
          i.dir.deleteSync(recursive: true);
        }
        review.remove(i.meta.id);
        report.dropped.add(i.meta.slug);
        continue;
      }
      seen.addAll(keys);
    }
  }

  /// Double saves (client 30 Nov): of the same word twice in one file only
  /// the later copy stays (two files in one run both stay: their names say
  /// nothing about which was saved last); an exact copy of a waiting or
  /// library word is dropped unless text was cut after its versioning (that
  /// text must stay visible); a changed copy of a waiting word takes its
  /// place (the old folder goes). Runs are in upload order, so a later run's
  /// copy is the newer one.
  List<CheckedPiece> _newest(
    List<CheckedPiece> checked,
    List<Entry> library,
    Map<String, _Item> review,
    FunnelReport report,
  ) {
    Set<String> keysOf(CheckedPiece p) => <String>{
      normalizeKey(p.slug),
      normalizeKey(p.entry.title),
    };
    final List<CheckedPiece> last = <CheckedPiece>[];
    final Set<String> seen = <String>{};
    for (final CheckedPiece p in checked.reversed) {
      final String file = p.submission.source;
      final Set<String> keys = <String>{
        for (final k in keysOf(p)) '$file\u0000$k',
      };
      if (keys.any(seen.contains)) {
        report.dropped.add(p.slug);
        continue;
      }
      seen.addAll(keys);
      last.insert(0, p);
    }
    final List<CheckedPiece> out = <CheckedPiece>[];
    for (final CheckedPiece p in last) {
      final Set<String> keys = keysOf(p);
      final String text = p.text.trim();
      final bool cut =
          _isText(p.removed) ||
          p.problems.any(
            (FunnelProblem x) =>
                (x.code == ProblemCode.trimmedAfterVersioning &&
                    _isText(x.detail ?? '')) ||
                x.code == ProblemCode.wordsCutAfterVersioning,
          );
      final List<_Item> waiting = <_Item>[
        for (final _Item i in review.values)
          if (<String>{
            normalizeKey(i.meta.slug),
            normalizeKey(i.meta.title),
          }.any(keys.contains))
            i,
      ];
      final bool inLibrary = library.any(
        (Entry e) =>
            _fileOf[e] != null &&
            _keys(e).any(keys.contains) &&
            _readOr(_fileOf[e]!.path, '').trim() == text,
      );
      if (!cut &&
          (inLibrary || waiting.any((_Item i) => i.text.trim() == text))) {
        report.dropped.add(p.slug);
        continue;
      }
      for (final _Item old in waiting) {
        if (!dryRun) {
          old.dir.deleteSync(recursive: true);
        }
        review.remove(old.meta.id);
      }
      out.add(p);
    }
    return out;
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
              (x) =>
                  x.code == ProblemCode.trimmedAfterVersioning ||
                  x.code == ProblemCode.wordsCutAfterVersioning,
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
    // A link here could point at a root entry: replace the link, never its target.
    if (FileSystemEntity.isLinkSync(path)) {
      Link(path).deleteSync();
    }
    File(path)
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(text);
  }
}

/// Cut text worth keeping: any letter or digit. A bare code fence or rule
/// (Copilot entries often end with ```) is not.
bool _isText(String s) => RegExp(r'[\p{L}\p{N}]', unicode: true).hasMatch(s);

int _bySource(ReviewMeta a, ReviewMeta b) {
  final int s = a.source.compareTo(b.source);
  return s != 0 ? s : a.piece.compareTo(b.piece);
}
