// The review list: one GitHub issue task line per waiting word. The author
// ticks a box; only exact, canonical ticked lines are read back, so text in
// a word's title can never approve anything. Pure Dart.

import 'dart:convert';
import 'dart:math';

import 'package:lexomasticon/features/funnel/domain/funnel_checks.dart';

final RegExp _reviewId = RegExp(r'^r[0-9a-f]{32}$');

/// `r` + 32 lowercase hex: 128 random bits. Callers still check the folder
/// is free before using it.
String generateReviewId(Random rng) {
  final StringBuffer b = StringBuffer('r');
  for (int i = 0; i < 16; i++) {
    b.write(rng.nextInt(256).toRadixString(16).padLeft(2, '0'));
  }
  return '$b';
}

bool isReviewId(String s) => _reviewId.hasMatch(s);

/// What `funnel/review/<id>/meta.json` holds.
class ReviewMeta {
  const ReviewMeta({
    required this.id,
    required this.slug,
    required this.title,
    required this.source,
    required this.piece,
    required this.problems,
  });

  final String id;

  /// The library file name without `.md`.
  final String slug;
  final String title;

  /// The uploaded file it came from, and its position in that file.
  final String source;
  final int piece;
  final List<FunnelProblem> problems;

  bool get blocking => problems.any((p) => p.blocking);

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'slug': slug,
    'title': title,
    'source': source,
    'piece': piece,
    'blocking': blocking,
    'problems': <Map<String, Object?>>[for (final p in problems) p.toJson()],
  };

  static ReviewMeta fromJson(Map<String, Object?> json) => ReviewMeta(
    id: '${json['id']}',
    slug: '${json['slug']}',
    title: '${json['title']}',
    source: '${json['source']}',
    piece: (json['piece'] as num?)?.toInt() ?? 0,
    problems: <FunnelProblem>[
      for (final Object? p
          in (json['problems'] as List<Object?>?) ?? <Object?>[])
        FunnelProblem.fromJson(
          (p! as Map<Object?, Object?>).cast<String, Object?>(),
        ),
    ],
  );
}

const int _titleCap = 80;
final RegExp _markdownControl = RegExp(r'[\\\[\]()*_`#@<>|~!]');

/// The title on one line, Markdown-escaped, at most 80 characters (+ `…`).
String displayTitle(String title) {
  String t = title.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (t.length > _titleCap) {
    t = '${t.substring(0, _titleCap)}…';
  }
  return t.replaceAllMapped(_markdownControl, (m) => '\\${m[0]}');
}

/// A newer version of a library word: a second line lets the author throw
/// the upload away (also when it needs fixing); ticking the word itself
/// replaces the library copy only when nothing blocks it.
bool isLibraryDuplicate(ReviewMeta m) =>
    m.problems.any((p) => p.code == ProblemCode.duplicateOfLibrary);

/// `- [ ] r<id> · <title>`, or `- r<id> · <title> · needs fixing` for a word
/// that can't be approved (no box to tick). A newer version of a library
/// word says so, as ticking it replaces the old one, and gets a
/// `- [ ] discard r<id> · <title>` line under it.
/// A word followed by cut words gets a count (no untrusted text) after it.
String issueLine(ReviewMeta m, {bool ticked = false}) {
  final bool dup = isLibraryDuplicate(m);
  final String line = m.blocking
      ? '- ${m.id} · ${displayTitle(m.title)} · needs fixing'
      : '- [${ticked ? 'x' : ' '}] ${m.id} · ${displayTitle(m.title)}'
            '${dup ? ' · already in the library (ticking replaces it)' : ''}';
  final String discard = dup
      ? '\n- [ ] discard ${m.id} · ${displayTitle(m.title)} '
            '(tick to throw this upload away)'
      : '';
  final int cut = m.problems
      .where((FunnelProblem p) => p.code == ProblemCode.wordsCutAfterVersioning)
      .fold(
        0,
        (int n, FunnelProblem p) => n + '${p.detail}'.split(', ').length,
      );
  return cut == 0
      ? '$line$discard'
      : '$line · $cut more word${cut == 1 ? '' : 's'} after it '
            '${cut == 1 ? 'was' : 'were'} cut: upload them again$discard';
}

final RegExp _tickedLine = RegExp(r'^- \[[xX]\] (r[0-9a-f]{32}) · ');
final RegExp _discardLine = RegExp(r'^- \[[xX]\] discard (r[0-9a-f]{32}) · ');
final RegExp _anyId = RegExp(r'r[0-9a-f]{32}');

/// Ids on exact ticked lines that hold exactly one id.
Set<String> tickedIds(String body) => <String>{
  for (final String line in body.split(RegExp(r'\r?\n')))
    if (_tickedLine.firstMatch(line) case final RegExpMatch m
        when _anyId.allMatches(line).length == 1)
      m[1]!,
};

/// Ids on exact ticked discard lines that hold exactly one id.
Set<String> discardedIds(String body) => <String>{
  for (final String line in body.split(RegExp(r'\r?\n')))
    if (_discardLine.firstMatch(line) case final RegExpMatch m
        when _anyId.allMatches(line).length == 1)
      m[1]!,
};

/// GitHub's issue body limit is 65,536 characters; stay well under it.
const int kIssueBodyCap = 60000;

/// The header when ticking is switched on (`funnel/settings.md`).
const String kIssueHeaderTick =
    'Tick a word to add it to the library; it appears in the next build. '
    'Words marked "needs fixing" can\'t be ticked: fix the file and upload it '
    'again. Full problem list: funnel/review/SUMMARY.md';

const String kIssueHeader =
    'New words go into the library by themselves and appear in the next '
    'build. Only these wait for you: new copies of library words (tick to '
    'replace the old one, or throw the copy away), and words marked "needs '
    'fixing" (fix the file and upload it again). Full problem list: '
    'funnel/review/SUMMARY.md';

/// The review list as issue bodies, each under [kIssueBodyCap] UTF-8 bytes,
/// keeping the ticks in [ticked].
List<String> packIssueBodies(
  List<ReviewMeta> items,
  Set<String> ticked, {
  String stats = '',
  String header = kIssueHeader,
}) {
  // Duplicates first, under their own headings, so they stand out (client
  // 1 Dec); the order inside each group is kept.
  int group(ReviewMeta m) => isLibraryDuplicate(m)
      ? 0
      : m.problems.any((p) => p.code == ProblemCode.alreadyOnReview)
      ? 1
      : 2;
  final List<List<ReviewMeta>> groups = <List<ReviewMeta>>[
    <ReviewMeta>[],
    <ReviewMeta>[],
    <ReviewMeta>[],
  ];
  for (final ReviewMeta m in items) {
    groups[group(m)].add(m);
  }
  final List<String> headings = <String>[
    '### Already in the library (${groups[0].length}): tick to replace, or '
        'tick discard to throw the upload away',
    '### Waiting twice (${groups[1].length}): tick the copy to keep',
    '### New words (${groups[2].length})',
  ];

  final List<String> bodies = <String>[];
  StringBuffer body = StringBuffer();
  int bytes = 0;
  void start() {
    body = StringBuffer(
      stats.isEmpty ? '$header\n\n' : '$header\n\n$stats\n\n',
    );
    bytes = utf8.encode('$body').length;
  }

  void put(String text) {
    body.write(text);
    bytes += utf8.encode(text).length;
  }

  start();
  bool empty = true;
  for (int g = 0; g < groups.length; g++) {
    if (groups[g].isEmpty) {
      continue;
    }
    final String heading = '${headings[g]}\n';
    final int headingSize = utf8.encode(heading).length;
    bool first = true;
    for (final ReviewMeta m in groups[g]) {
      final String line = '${issueLine(m, ticked: ticked.contains(m.id))}\n';
      final int size = utf8.encode(line).length + (first ? headingSize : 0);
      // A heading goes in only together with its first word, so it never
      // stands alone or pushes a body over the cap.
      if (!empty && bytes + size >= kIssueBodyCap) {
        bodies.add('$body');
        start();
        first = true;
      }
      if (first) {
        put(heading);
        first = false;
      }
      put(line);
      empty = false;
    }
  }
  if (!empty) {
    bodies.add('$body');
  }
  return bodies;
}

/// The count line at the top of the review list.
String issueStats({
  required int library,
  required int waiting,
  required int added,
}) =>
    'Library: $library words · waiting: $waiting · added through the '
    'funnel: $added';

final RegExp _addedCount = RegExp(r'tick:\s*(\d+)');

/// How many words ticks have moved into the library, from
/// `funnel/added.md` (0 when missing or unreadable).
int addedCount(String text) =>
    int.tryParse(_addedCount.firstMatch(text)?.group(1) ?? '') ?? 0;

String addedMarkdown(int n) =>
    '# Added through the funnel\n\nWords moved into the library by a tick: '
    '$n\n';

/// The note posted on the review list after a run that changed something,
/// so GitHub emails the author what happened (client 9 Dec); null when
/// nothing did. Lists are word titles, each Markdown-escaped.
String? runReport({
  required String mention,
  required List<String> added,
  required List<String> discarded,
  required List<String> dropped,
  required List<ReviewMeta> waiting,
}) {
  if (added.isEmpty && discarded.isEmpty && dropped.isEmpty) {
    return null;
  }
  final List<String> library = <String>[
    for (final ReviewMeta m in waiting)
      if (isLibraryDuplicate(m)) m.title,
  ];
  final List<String> fixing = <String>[
    for (final ReviewMeta m in waiting)
      if (m.blocking && !isLibraryDuplicate(m)) m.title,
  ];
  final StringBuffer b = StringBuffer('$mention the funnel just ran.\n');
  void list(String label, List<String> words) {
    if (words.isEmpty) {
      return;
    }
    String line = words.map(displayTitle).join(', ');
    if (line.length > _reportCap) {
      line = '${line.substring(0, line.lastIndexOf(', ', _reportCap))}, …';
    }
    b.write('\n**$label (${words.length}):** $line\n');
  }

  list('Added to the library', added);
  list('Thrown away by your discard tick', discarded);
  list('Repeats dropped (an exact or older copy)', dropped);
  list(
    'Waiting for you: already in the library, tick replace or discard',
    library,
  );
  list('Waiting for you: needs fixing', fixing);
  return '$b';
}

const int _reportCap = 12000;

/// The full report: every word with every problem, for SUMMARY.md.
String reviewSummary(List<ReviewMeta> items) {
  final StringBuffer b = StringBuffer('# Funnel review: full problem list\n\n');
  if (items.isEmpty) {
    b.writeln('Nothing waiting for review.');
  }
  for (final ReviewMeta m in items) {
    b.writeln('## ${displayTitle(m.title)} (${m.id})');
    b.writeln(
      m.blocking
          ? '**Needs fixing before it can be ticked.**'
          : 'Ready to tick.',
    );
    b.writeln('From `${m.source}`, entry ${m.piece + 1}.');
    for (final FunnelProblem p in m.problems) {
      b.writeln('- ${p.blocking ? '**blocking** ' : ''}${problemText(p)}');
    }
    b.writeln();
  }
  return '$b';
}

/// Plain words for the author.
String problemText(FunnelProblem p) {
  final String d = p.detail ?? '';
  return switch (p.code) {
    ProblemCode.notAnEntry => 'Not a word entry (no title and definitions).',
    ProblemCode.notDiscoverable =>
      'The app would not pick this file up ($d): it needs a `type:` line in '
          'its front matter and a normal file name.',
    ProblemCode.unsafeName => 'The title "$d" can\'t be used as a file name.',
    ProblemCode.missingDefinitions => 'No definitions section.',
    ProblemCode.duplicateOfLibrary =>
      'Already in the library as "$d": tick it to replace the library copy, '
          'or tick its discard line to throw this upload away.',
    ProblemCode.trimmedAfterVersioning =>
      'Text after the versioning section was removed: "$d"',
    ProblemCode.wordsCutAfterVersioning =>
      'These words came after the versioning section with their headings '
          'lost, so they were cut: $d. Upload them again in a new file.',
    ProblemCode.missingSection => 'Missing sections: $d.',
    ProblemCode.seedMissing => 'The word is not in its own continuum line.',
    ProblemCode.seedNotAtSeven =>
      'The word is not at (7) in its continuum: $d.',
    ProblemCode.linkWithoutEntry => 'Links to words with no entry yet: $d.',
    ProblemCode.americanSpelling => 'American spelling: $d.',
    ProblemCode.capitalNotName =>
      'Capitals that are not names (make them lowercase): $d.',
    ProblemCode.alreadyOnReview =>
      'This word is already waiting for review ($d).',
    ProblemCode.duplicateInBatch =>
      'The same word appears twice in this upload.',
  };
}
