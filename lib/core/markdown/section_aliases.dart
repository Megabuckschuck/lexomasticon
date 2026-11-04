// Which section headings feed the Surface. Matched after
// [normalizeHeading]; add a heading variant with one line here.

/// The Surface definition line comes from the first of these sections.
const Set<String> definitionAliases = <String>{
  'elementary definition',
  'definition',
  'definitions',
  'meaning',
};

/// The Lexical Family (Related Entries) box comes from the first of these.
const Set<String> relatedAliases = <String>{
  'related entries',
  'references related words',
  'references',
  'related',
  'crosslinks',
  'lexical family',
};

/// Lowercase, trimmed, no leading `1.` / `1)`, no trailing `:`, single
/// spaces, `&` read as `and`.
/// A word's own 1–15 ladder heading, after [normalizeHeading]:
/// `III. THE HUNGRY CONTINUUM (1 – 15 MATRIX)` in the Epicheirema template.
final RegExp kContinuumMatrixHeading = RegExp(r'\bcontinuum\b.*\bmatrix\b');

String normalizeHeading(String heading) => heading
    .toLowerCase()
    .replaceAll('&', ' and ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim()
    .replaceFirst(RegExp(r'^\d+[.)]\s*'), '')
    .replaceFirst(RegExp(r'^[ivx]+\.\s+'), '')
    .replaceFirst(RegExp(r'\s*:$'), '');

/// With The Works shows these sections folded (tap to open): long blocks
/// such as Morse code and the translations.
const Set<String> accordionAliases = <String>{
  'morse code',
  'morse',
  'global translations',
  'translations',
  'translation',
};

/// Labels that open a section when a paragraph starts with them in bold
/// (`**Etymology** From Greek…`), as in the client's Dense Obsidian
/// exemplar. Other bold openers stay text.
const Set<String> inlineSectionLabels = <String>{
  'etymology',
  'definition',
  'definitions',
  'usage',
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
  'morse code',
  'global translations',
  'translations',
  'lexomasticon continuum',
  'continuum trail',
  'seed continuum',
  'discovery value',
  'versioning',
};
