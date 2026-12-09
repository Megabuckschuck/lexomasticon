// The word funnel's checks: what a new entry must pass before the author can
// tick it into the library. Blocking problems make an entry unapprovable;
// warnings are listed and the author decides. Pure Dart.

import 'package:lexomasticon/core/markdown/entry_parser.dart';
import 'package:lexomasticon/core/markdown/section_aliases.dart';
import 'package:lexomasticon/core/markdown/section_reading.dart';
import 'package:lexomasticon/features/corpus/domain/corpus_discovery.dart';
import 'package:lexomasticon/features/corpus/domain/corpus_import.dart';
import 'package:lexomasticon/features/corpus/domain/corpus_index.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/corpus/domain/versioning_trim.dart';
import 'package:lexomasticon/features/funnel/domain/british_spelling.dart';

enum ProblemCode {
  // Blocking.
  notAnEntry,
  notDiscoverable,
  unsafeName,
  missingDefinitions,
  duplicateOfLibrary,
  // Warnings.
  trimmedAfterVersioning,
  wordsCutAfterVersioning,
  missingSection,
  seedMissing,
  seedNotAtSeven,
  linkWithoutEntry,
  americanSpelling,
  capitalNotName,
  alreadyOnReview,
  duplicateInBatch,
}

const Set<ProblemCode> kBlockingCodes = <ProblemCode>{
  ProblemCode.notAnEntry,
  ProblemCode.notDiscoverable,
  ProblemCode.unsafeName,
  ProblemCode.missingDefinitions,
};

class FunnelProblem {
  const FunnelProblem(this.code, [this.detail]);

  final ProblemCode code;
  final String? detail;

  bool get blocking => kBlockingCodes.contains(code);

  Map<String, Object?> toJson() => <String, Object?>{
    'code': code.name,
    'blocking': blocking,
    if (detail != null) 'detail': detail,
  };

  static FunnelProblem fromJson(Map<String, Object?> json) => FunnelProblem(
    ProblemCode.values.byName('${json['code']}'),
    json['detail'] as String?,
  );

  @override
  String toString() => detail == null ? code.name : '${code.name}: $detail';
}

/// Types that may be prose without definitions (frameworks, collections and
/// the Surface-only kinds). Every other type, a typo included, is checked as
/// a word entry: definitions and the full template.
const Set<String> kProseTypes = <String>{
  ...kSurfaceOnlyMarkers,
  'system_framework',
  'vocabulary_collection',
  'vocabulary_experience_layer',
  'lexomasticon-reference',
};

/// One required part of the Epicheirema template.
class TemplateSection {
  const TemplateSection(this.name, this.headings);

  /// As written in the Copilot prompt (`### etymology`).
  final String name;

  /// Accepted headings after [normalizeHeading]; empty = the part-of-speech
  /// line under the title (`*hungry (adjective)*`).
  final Set<String> headings;
}

const String kTemplateVersion = '1.4';

/// The sections every word entry carries (template v[kTemplateVersion]).
/// The Copilot prompt is generated from this list.
final List<TemplateSection> kEpicheiremaRequired = <TemplateSection>[
  const TemplateSection('part of speech', <String>{}),
  TemplateSection('etymology', roleAliases[SectionRole.etymology]!),
  TemplateSection('definitions', roleAliases[SectionRole.definitions]!),
  TemplateSection('usage examples', roleAliases[SectionRole.usage]!),
  const TemplateSection('lexical family', relatedAliases),
  const TemplateSection('synonyms', <String>{'synonyms'}),
  const TemplateSection('antonyms', <String>{'antonyms'}),
  TemplateSection(
    'lexomasticon continuum',
    roleAliases[SectionRole.continuumTrail]!,
  ),
  const TemplateSection('versioning', <String>{'versioning'}),
];

/// One entry as uploaded: a whole file, or one piece of a bulk file.
class Submission {
  const Submission(this.source, this.piece, this.text, {this.bulk = false});

  /// Path of the uploaded file (`funnel/inbox/…`).
  final String source;

  /// 0-based position in its file.
  final int piece;
  final String text;

  /// The file held several entries; each is named by its own title.
  final bool bulk;
}

/// Section names Copilot writes as plain lines when its answer is copied as
/// text (`etymology` alone on a line).
const Set<String> _plainLabels = <String>{
  'etymology',
  'definitions',
  'usage examples',
  'pronunciation',
  'lexical family',
  'rhyming words',
  'synonyms',
  'antonyms',
  'homophones / homonyms',
  'human quality mapping',
  'search matches',
  'word-game metadata',
  'lexomasticon continuum',
  'discovery value',
  'versioning',
};

final RegExp _fenceLine = RegExp(r'^\s*```[\w-]*\s*$');
final RegExp _bareTitle = RegExp(
  r"^[\p{L}][\p{L}\p{M}\p{N}'’ .-]{0,60}$",
  unicode: true,
);

/// Copilot answers copied one word per grey code box, each title a bare line
/// above its `noun · … · Continuum Seed` line (client 9 Dec: 802 words stuck
/// as 3 unsplit files). The boxes come off, each title becomes `## title`
/// and each plain section name a `###` heading. Anything else is unchanged.
String unboxCopilot(String content) {
  final List<String> lines = content.split('\n');
  if (!lines.any(_fenceLine.hasMatch)) {
    return content;
  }
  bool isLabel(String l) => _plainLabels.contains(l.trim().toLowerCase());
  bool isTitle(int i) {
    final String t = lines[i].trim();
    if (!_bareTitle.hasMatch(t) || isLabel(t)) {
      return false;
    }
    for (int j = i + 1; j < lines.length; j++) {
      final String next = lines[j].trim();
      if (next.isNotEmpty) {
        return next.contains(' · ') && !next.startsWith('#');
      }
    }
    return false;
  }

  final Set<int> titles = <int>{
    for (int i = 0; i < lines.length; i++)
      if (isTitle(i)) i,
  };
  if (titles.isEmpty) {
    return content;
  }
  final List<String> out = <String>[];
  bool continuum = false;
  bool afterTitle = false;
  for (int i = 0; i < lines.length; i++) {
    final String l = lines[i];
    final String t = l.trim();
    if (_fenceLine.hasMatch(l)) {
      continue;
    }
    if (titles.contains(i)) {
      out.add('## $t');
      continuum = false;
      afterTitle = true;
      continue;
    }
    if (isLabel(t) || t.startsWith('#')) {
      out.add(t.startsWith('#') ? l : '### $t');
      continuum = t.toLowerCase().endsWith('lexomasticon continuum');
      afterTitle = false;
      continue;
    }
    if (afterTitle && t.isNotEmpty) {
      // `noun · /ipa/ · …` → `*noun* · …`, as the parser reads it; a note in
      // brackets after the word moves behind the dot.
      out.add(
        l.replaceFirstMapped(
          _plainPos,
          (m) => '*${m[1]}* · ${m[2] == null ? '' : '${m[2]} · '}',
        ),
      );
      afterTitle = false;
      continue;
    }
    if (continuum) {
      // One bullet per stop (`(7) word` or `7. word`), so the unlinked seed
      // line stands on its own and reads as the seed.
      final RegExpMatch? m = _plainStop.firstMatch(t);
      if (m != null) {
        out.add('* (${m[1] ?? m[2]}) ${t.substring(m.end)}');
        continue;
      }
    }
    out.add(l);
  }
  return out.join('\n');
}

final RegExp _plainPos = RegExp(r'^([a-z][a-z ,./-]{0,30}?)\s*(\([^)]*\))? · ');
final RegExp _plainStop = RegExp(r'^(?:\((\d{1,2})\)|(\d{1,2})\.)\s+');

/// [content] split into one submission per entry.
List<Submission> splitSubmission(String source, String content) {
  final List<String> pieces = splitBulkFile(unboxCopilot(content));
  return <Submission>[
    for (int i = 0; i < pieces.length; i++)
      Submission(source, i, pieces[i], bulk: pieces.length > 1),
  ];
}

/// The words that already have a home: library entries and review items.
class FunnelKeys {
  FunnelKeys({
    required Iterable<Entry> library,
    Map<String, String> review = const <String, String>{},
    Iterable<String> names = const <String>[],
  }) : _names = <String>{
         ...names.map(normalizeKey),
         for (final Entry e in library)
           if (e.isProperNoun) ..._keysOf(e),
       },
       _library = <String, String>{
         for (final Entry e in library) ...<String, String>{
           normalizeKey(e.id): e.title,
           normalizeKey(e.title): e.title,
         },
       },
       _review = <String, String>{
         for (final MapEntry<String, String> r in review.entries)
           normalizeKey(r.key): r.value,
       };

  final Map<String, String> _library;

  /// Proper nouns in the library plus the names in `funnel/settings.md`.
  final Set<String> _names;

  /// Normalized word → review id.
  final Map<String, String> _review;

  String? libraryTitle(String key) => _library[key];
  String? reviewId(String key) => _review[key];
  bool isName(String key) => _names.contains(key);
  bool known(String key) =>
      _library.containsKey(key) || _review.containsKey(key);
}

class CheckedPiece {
  const CheckedPiece({
    required this.submission,
    required this.entry,
    required this.text,
    required this.slug,
    required this.problems,
    this.removed = '',
  });

  final Submission submission;
  final Entry entry;

  /// The entry as it would join the library (versioning chatter removed).
  final String text;
  final String slug;
  final List<FunnelProblem> problems;

  /// What the versioning trim cut, for the full report.
  final String removed;

  String get destName => '$slug.md';
  bool get blocking => problems.any((p) => p.blocking);
}

/// Checks every submission of one run. Links and duplicates see the whole
/// batch, so an entry may link to a word uploaded alongside it.
List<CheckedPiece> checkBatch(List<Submission> batch, FunnelKeys keys) {
  final List<(Submission, Entry, VersioningTrim)> parsed =
      <(Submission, Entry, VersioningTrim)>[
        for (final Submission s in batch) _parse(s),
      ];
  final Set<String> batchKeys = <String>{
    for (final (_, Entry e, _) in parsed) ..._keysOf(e),
  };
  final Set<String> batchNames = <String>{
    for (final (_, Entry e, _) in parsed)
      if (e.isProperNoun) ..._keysOf(e),
  };
  bool isName(String k) => keys.isName(k) || batchNames.contains(k);
  final Set<String> seen = <String>{};
  return <CheckedPiece>[
    for (final (Submission s, Entry e, VersioningTrim t) in parsed)
      _check(s, e, t, keys, batchKeys, seen, isName),
  ];
}

(Submission, Entry, VersioningTrim) _parse(Submission s) {
  final VersioningTrim t = trimAfterVersioning(s.text);
  final String base = s.source.split('/').last;
  Entry e = parseEntry(t.text, fileName: base);
  if (s.bulk) {
    e = parseEntry(t.text, fileName: '${e.title}.md');
  }
  return (s, e, t);
}

Set<String> _keysOf(Entry e) => <String>{
  normalizeKey(e.id),
  normalizeKey(e.title),
};

CheckedPiece _check(
  Submission s,
  Entry e,
  VersioningTrim t,
  FunnelKeys keys,
  Set<String> batchKeys,
  Set<String> seen,
  bool Function(String key) isName,
) {
  final List<FunnelProblem> problems = <FunnelProblem>[];
  final String slug = e.id;
  final String dest = '$slug.md';
  bool has(ParseWarningKind k) => e.warnings.any((w) => w.kind == k);

  // Blocking.
  if (!isSafeSlug(slug) || (s.bulk && !isSafeSlug(e.title.trim()))) {
    problems.add(FunnelProblem(ProblemCode.unsafeName, e.title));
  }
  if (!isCorpusFileName(dest) || !isCorpusSource(t.text)) {
    problems.add(FunnelProblem(ProblemCode.notDiscoverable, dest));
  }
  final bool lexical = !kProseTypes.contains(e.type);
  if (has(ParseWarningKind.parseError) ||
      has(ParseWarningKind.invalidFrontMatter) ||
      (has(ParseWarningKind.missingDefinition) &&
          (has(ParseWarningKind.missingTitle) ||
              has(ParseWarningKind.missingFrontMatter)))) {
    problems.add(const FunnelProblem(ProblemCode.notAnEntry));
  } else if (lexical && has(ParseWarningKind.missingDefinition)) {
    problems.add(const FunnelProblem(ProblemCode.missingDefinitions));
  }
  final Set<String> own = _keysOf(e);
  for (final String k in own) {
    final String? title = keys.libraryTitle(k);
    if (title != null) {
      problems.add(FunnelProblem(ProblemCode.duplicateOfLibrary, title));
      break;
    }
  }

  // Warnings.
  if (t.removed.isNotEmpty) {
    final List<String> cut = cutEntryTitles(t.removed);
    problems.add(
      cut.isEmpty
          ? FunnelProblem(
              ProblemCode.trimmedAfterVersioning,
              t.removed.split('\n').first,
            )
          : FunnelProblem(ProblemCode.wordsCutAfterVersioning, cut.join(', ')),
    );
  }
  if (lexical) {
    final List<String> missing = missingTemplateSections(e);
    if (missing.isNotEmpty) {
      problems.add(
        FunnelProblem(ProblemCode.missingSection, missing.join(', ')),
      );
    }
    problems.addAll(seedProblems(e));
  }
  final List<String> red = linksWithoutEntry(e, (k) {
    return keys.known(k) || batchKeys.contains(k);
  });
  if (red.isNotEmpty) {
    problems.add(FunnelProblem(ProblemCode.linkWithoutEntry, red.join(', ')));
  }
  final List<SpellingHit> us = americanSpellings(proseOf(e));
  if (us.isNotEmpty) {
    problems.add(
      FunnelProblem(
        ProblemCode.americanSpelling,
        us.map((h) => '${h.us} → ${h.uk}').join(', '),
      ),
    );
  }
  final List<String> caps = capitalsNotNames(e, isName);
  if (caps.isNotEmpty) {
    problems.add(FunnelProblem(ProblemCode.capitalNotName, caps.join(', ')));
  }
  for (final String k in own) {
    final String? id = keys.reviewId(k);
    if (id != null) {
      problems.add(FunnelProblem(ProblemCode.alreadyOnReview, id));
      break;
    }
  }
  if (own.any(seen.contains)) {
    problems.add(const FunnelProblem(ProblemCode.duplicateInBatch));
  }
  seen.addAll(own);

  return CheckedPiece(
    submission: s,
    entry: e,
    text: t.text,
    slug: slug,
    problems: problems,
    removed: t.removed,
  );
}

final RegExp _upperFirst = RegExp(r'^\p{Lu}', unicode: true);
final RegExp _rankLead = RegExp(r'^\(\d{1,2}\)\s*');

/// Capitalised words in the lexical family links and the continuum line
/// that are not names (client 16 Nov). Family Theme is plain text, so its
/// Title Case labels are never links and never listed. Each word once.
List<String> capitalsNotNames(Entry e, bool Function(String key) isName) {
  final List<LinkRef> words = <LinkRef>[
    ...e.related,
    for (final Section s in allSections(e))
      if (roleOf(s) == SectionRole.continuumTrail)
        for (final ContinuumStop stop in continuumLine(s, e))
          LinkRef(stop.link.target, stop.label.replaceFirst(_rankLead, '')),
  ];
  final Set<String> out = <String>{};
  for (final LinkRef w in words) {
    final String label = w.label.trim();
    if (_upperFirst.hasMatch(label) &&
        !isName(normalizeKey(w.target)) &&
        !isName(normalizeKey(label))) {
      out.add(label);
    }
  }
  return out.toList();
}

final RegExp _namesLine = RegExp(
  r'^\s*names\s*:(.*)$',
  caseSensitive: false,
  multiLine: true,
);

/// `Names: Gambrinus, Guido of Arezzo` in `funnel/settings.md`: names that
/// keep their capital but have no entry of their own.
/// `Add new words without a tick: yes` in `funnel/settings.md` (client
/// 9 Dec). Off when the line is missing or says anything else.
bool autoAddFromSettings(String settings) => RegExp(
  r'^\s*add new words without a tick:\s*yes\b',
  caseSensitive: false,
  multiLine: true,
).hasMatch(settings);

List<String> namesFromSettings(String settings) => <String>[
  for (final String n
      in (_namesLine.firstMatch(settings)?.group(1) ?? '').split(','))
    if (n.trim().isNotEmpty) n.trim(),
];

/// A file name stem that stays inside its folder.
bool isSafeSlug(String slug) =>
    slug.isNotEmpty &&
    slug.length <= 120 &&
    !slug.contains('/') &&
    !slug.contains(r'\') &&
    !slug.contains('..') &&
    !slug.startsWith('.');

/// Every section and subsection, in file order.
List<Section> allSections(Entry e) {
  final List<Section> out = <Section>[];
  void walk(List<Section> ss) {
    for (final Section s in ss) {
      out.add(s);
      walk(s.subsections);
    }
  }

  walk(e.sections);
  return out;
}

/// Template sections [e] lacks, by [TemplateSection.name].
List<String> missingTemplateSections(Entry e) {
  final Set<String> headings = <String>{
    for (final Section s in allSections(e)) normalizeHeading(s.heading),
  };
  return <String>[
    for (final TemplateSection t in kEpicheiremaRequired)
      if (t.headings.isEmpty
          ? e.partOfSpeech == null
          : !t.headings.any(headings.contains))
        t.name,
  ];
}

/// The seed must be on its own continuum line, at rank (7), or in the middle
/// when the line has no ranks.
List<FunnelProblem> seedProblems(Entry e) {
  final List<Section> lines = <Section>[
    for (final Section s in allSections(e))
      if (roleOf(s) == SectionRole.continuumTrail) s,
  ];
  if (lines.isEmpty) {
    return const <FunnelProblem>[];
  }
  final List<ContinuumStop> stops = continuumLine(lines.first, e);
  final int at = stops.indexWhere((s) => s.seed);
  if (at < 0) {
    return const <FunnelProblem>[FunnelProblem(ProblemCode.seedMissing)];
  }
  final int? rank = stops[at].rank;
  final bool placed = rank != null ? rank == 7 : at * 2 == stops.length - 1;
  return placed
      ? const <FunnelProblem>[]
      : <FunnelProblem>[
          FunnelProblem(
            ProblemCode.seedNotAtSeven,
            rank == null ? 'position ${at + 1} of ${stops.length}' : '($rank)',
          ),
        ];
}

/// `[[links]]` whose word has no entry ([known] says which do), each once.
List<String> linksWithoutEntry(Entry e, bool Function(String key) known) {
  final Set<String> self = _keysOf(e);
  final Map<String, String> out = <String, String>{};
  for (final Section s in allSections(e)) {
    for (final LinkRef l in s.links) {
      final String target = l.target.split('#').first.trim();
      final String key = normalizeKey(target);
      if (key.isNotEmpty && !self.contains(key) && !known(key)) {
        out.putIfAbsent(key, () => target);
      }
    }
  }
  return out.values.toList(growable: false);
}

/// The entry's English text for the spelling check: every section except
/// Morse code and translations.
String proseOf(Entry e) => <String>[
  e.title,
  for (final Section s in allSections(e))
    if (!_foreign(s)) s.rawBody,
].join('\n');

/// Translations or Morse: other languages, not English prose. Matched by
/// name too, as headings vary ("Global Translations (21 Languages)").
bool _foreign(Section s) =>
    roleOf(s) == SectionRole.translations ||
    roleOf(s) == SectionRole.morse ||
    _foreignHeading.hasMatch(s.heading);

final RegExp _foreignHeading = RegExp(
  r'translation|morse',
  caseSensitive: false,
);

/// A `<details>` block of translations or Morse code (other languages, or
/// not words at all), as the client's files write them.
final RegExp _foreignDetails = RegExp(
  r'<details>\s*<summary>(?:(?!</summary>).)*(?:translation|morse)'
  r'(?:(?!</summary>).)*</summary>.*?</details>',
  caseSensitive: false,
  dotAll: true,
);

/// [text] with each translations / Morse `<details>` block blanked; its
/// line breaks stay, so line numbers still match the file.
String withoutForeignBlocks(String text) => text.replaceAllMapped(
  _foreignDetails,
  (Match m) => '\n' * '\n'.allMatches(m[0]!).length,
);

final RegExp _etymologyLine = RegExp(
  r'^[#*\s]*etymology[*:\s]*$',
  caseSensitive: false,
);
final RegExp _titleMarks = RegExp(r'^[#*\s]+|[*\s]+$');

/// Titles of whole entries in text cut after a versioning block, e.g. words
/// an AI wrote outside its code box (headings lost). Each entry's title is
/// the second non-blank line above its etymology label (title, part of
/// speech, etymology).
List<String> cutEntryTitles(String removed) {
  final List<String> lines = removed
      .split('\n')
      .map((String l) => l.trim())
      .where((String l) => l.isNotEmpty)
      .toList();
  return <String>[
    for (int i = 2; i < lines.length; i++)
      if (_etymologyLine.hasMatch(lines[i]))
        // No commas: the titles are stored comma-joined and counted back.
        lines[i - 2].replaceAll(_titleMarks, '').replaceAll(',', ''),
  ];
}
