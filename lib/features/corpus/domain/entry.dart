// The parsed form of one corpus file. Pure Dart (no Flutter imports), so the
// parser, the index and the tool/ scripts can use it, including in isolates.

import 'package:lexomasticon/core/markdown/markdown_blocks.dart';

/// Types and tags that make an entry Surface-only (no With The Works view).
const Set<String> kSurfaceOnlyMarkers = <String>{
  'encyclopedia',
  'adage',
  'phrase',
};

/// Words that always keep this exact casing on screen, wherever they appear
/// and however they were typed or written in a file.
const List<String> kFixedCaseWords = <String>['Lexomasticon'];

final List<RegExp> _fixedCasePatterns = <RegExp>[
  for (final w in kFixedCaseWords)
    RegExp(
      r'(?<![\p{L}\p{N}_])' + RegExp.escape(w) + r'(?![\p{L}\p{N}_])',
      caseSensitive: false,
      unicode: true,
    ),
];

/// Applies [kFixedCaseWords] to [text].
String fixCase(String text) {
  var out = text;
  for (var i = 0; i < kFixedCaseWords.length; i++) {
    out = out.replaceAll(_fixedCasePatterns[i], kFixedCaseWords[i]);
  }
  return out;
}

enum ParseWarningKind {
  strayLeadingLine,
  strayTrailingLine,
  missingFrontMatter,
  invalidFrontMatter,
  missingType,
  missingTitle,
  missingDefinition,
  duplicateKey,
  parseError,
}

/// A problem found while reading a file. Never fatal.
class ParseWarning {
  const ParseWarning(this.kind, [this.detail]);

  final ParseWarningKind kind;
  final String? detail;

  @override
  String toString() => detail == null ? kind.name : '${kind.name} ($detail)';

  @override
  bool operator ==(Object other) =>
      other is ParseWarning && other.kind == kind && other.detail == detail;

  @override
  int get hashCode => Object.hash(kind, detail);
}

/// One `[[target#heading|label]]` wiki-link.
class LinkRef {
  const LinkRef(this.target, this.label);

  /// The raw target, trimmed: the slug of the entry it points to.
  final String target;

  /// The alias if one was given, otherwise [target].
  final String label;

  @override
  bool operator ==(Object other) =>
      other is LinkRef && other.target == target && other.label == label;

  @override
  int get hashCode => Object.hash(target, label);

  @override
  String toString() => label == target ? target : '$target|$label';
}

/// A `##` section (or a `###`+ subsection), kept in file order.
class Section {
  Section({
    required this.heading,
    required this.level,
    required this.rawBody,
    this.subsections = const <Section>[],
    this.links = const <LinkRef>[],
  });

  /// Plain-text heading; '' for the text before the first `##`.
  final String heading;
  final int level;

  /// The markdown under the heading, up to the next heading of any level.
  final String rawBody;
  final List<Section> subsections;

  /// Links in [rawBody] only, in order, de-duplicated.
  final List<LinkRef> links;

  /// [rawBody] as display blocks (paragraphs and list items), read the first
  /// time a page shows them: doing it for the whole library at launch took
  /// most of the loading time.
  late final List<MdBlock> blocks = MarkdownBlocks.parse(rawBody);

  /// Links in this section and its subsections, in order, de-duplicated.
  List<LinkRef> get allLinks => <LinkRef>{
    ...links,
    for (final s in subsections) ...s.links,
  }.toList(growable: false);
}

class Entry {
  const Entry({
    required this.id,
    required this.title,
    required this.type,
    this.tags = const <String>[],
    this.isProperNoun = false,
    this.partOfSpeech,
    this.definition,
    this.related = const <LinkRef>[],
    this.sections = const <Section>[],
    this.extra = const <String, Object?>{},
    this.warnings = const <ParseWarning>[],
  });

  /// Slug of the file name: `epicheirema`, `bidiurnal-seismic-pulse`.
  final String id;

  /// The H1 as plain text, exactly as written.
  final String title;

  /// `lexical_seed`, `encyclopedia`, `adage`, `phrase`, or anything else.
  final String type;
  final List<String> tags;
  final bool isProperNoun;
  final String? partOfSpeech;

  /// The Surface definition line, plain text.
  final String? definition;

  /// The Lexical Family (Related Entries) links.
  final List<LinkRef> related;

  /// Every section, in order, for The Works (M3).
  final List<Section> sections;

  /// Front-matter keys the engine doesn't use, untouched.
  final Map<String, Object?> extra;
  final List<ParseWarning> warnings;

  /// Case Flattening: lowercase unless flagged as a proper noun; the
  /// [kFixedCaseWords] keep their casing either way.
  String get displayTitle =>
      fixCase(isProperNoun ? title : title.toLowerCase());

  /// Structural Bypass marker (used from M3): no With The Works view.
  bool get isSurfaceOnly =>
      kSurfaceOnlyMarkers.contains(type) ||
      tags.any(kSurfaceOnlyMarkers.contains);

  Entry withWarning(ParseWarning warning) => Entry(
    id: id,
    title: title,
    type: type,
    tags: tags,
    isProperNoun: isProperNoun,
    partOfSpeech: partOfSpeech,
    definition: definition,
    related: related,
    sections: sections,
    extra: extra,
    warnings: <ParseWarning>[...warnings, warning],
  );

  @override
  String toString() => 'Entry($id)';
}

/// `Bidiurnal-Seismic Pulse.md` → `bidiurnal-seismic-pulse`.
String slugForFileName(String fileName) {
  final String base = fileName.split('/').last;
  final String stem = base.replaceFirst(kMarkdownExtension, '');
  return stem.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '-');
}

/// `.md`, and the slips seen in client files: `,md`, `.MD`, `.markdown`.
final RegExp kMarkdownExtension = RegExp(
  r'[.,](md|markdown)$',
  caseSensitive: false,
);
