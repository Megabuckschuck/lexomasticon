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
};

/// Lowercase, trimmed, no leading `1.` / `1)`, no trailing `:`, single
/// spaces, `&` read as `and`.
String normalizeHeading(String heading) => heading
    .toLowerCase()
    .replaceAll('&', ' and ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim()
    .replaceFirst(RegExp(r'^\d+[.)]\s*'), '')
    .replaceFirst(RegExp(r'\s*:$'), '');
