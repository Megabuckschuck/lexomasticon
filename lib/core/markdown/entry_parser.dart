import 'package:lexomasticon/core/markdown/front_matter.dart';
import 'package:lexomasticon/core/markdown/markdown_text.dart';
import 'package:lexomasticon/core/markdown/section_aliases.dart';
import 'package:lexomasticon/features/corpus/domain/corpus_index.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';

const String _defaultType = 'lexical_seed';
const Set<String> _knownKeys = <String>{
  'type',
  'tags',
  'is_proper_noun',
  'part_of_speech',
  'word',
  'word_core',
};

/// A heading with words; a stray `###` on its own is not one.
final RegExp _heading = RegExp(r'^(#{1,6})[ \t]+(?=.*[^ \t#])(.*?)[ \t#]*$');
final RegExp _listItem = RegExp(r'^[ \t]*(?:[*+-]|\d+[.)])[ \t]+');
final RegExp _rule = RegExp(r'^[ \t]*(?:-{3,}|\*{3,}|_{3,})[ \t]*$');
final RegExp _caution = RegExp(
  r'^\s*use code with caution\.?\s*$',
  caseSensitive: false,
);

/// Reads one corpus file. Never throws: every problem becomes a warning on
/// the returned [Entry].
Entry parseEntry(String source, {required String fileName}) {
  final String id = slugForFileName(fileName);
  try {
    return _parse(source, id);
  } catch (error) {
    return Entry(
      id: id,
      title: _titleFromId(id),
      type: _defaultType,
      warnings: <ParseWarning>[
        ParseWarning(ParseWarningKind.parseError, '$error'),
      ],
    );
  }
}

/// The file's lines without a BOM, with `\n` endings, and without the stray
/// `markdown` / code-fence lines before the front matter and the
/// `Use code with caution.` / fence lines at the end.
List<String> cleanLines(String source, [List<ParseWarning>? warnings]) {
  final List<String> lines = source
      .replaceFirst('﻿', '')
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n')
      .split('\n');
  int start = 0;
  bool strayLead = false;
  while (start < lines.length && _isLeadingStray(lines[start])) {
    strayLead |= lines[start].trim().isNotEmpty;
    start++;
  }
  // A short note pasted above the front matter, e.g.
  // `The Pristine Code Structure: infinity.md` then `markdown` then `---`.
  final int fence = _frontMatterBelowNote(lines, start);
  if (fence > start) {
    start = fence;
    strayLead = true;
  }
  int end = lines.length;
  bool strayTrail = false;
  while (end > start && _isTrailingStray(lines[end - 1])) {
    strayTrail |= lines[end - 1].trim().isNotEmpty;
    end--;
  }
  if (strayLead) {
    warnings?.add(const ParseWarning(ParseWarningKind.strayLeadingLine));
  }
  if (strayTrail) {
    warnings?.add(const ParseWarning(ParseWarningKind.strayTrailingLine));
  }
  return lines.sublist(start, end);
}

/// How many lines may sit above the front matter and still be a note.
const int _maxNoteLines = 4;
final RegExp _yamlKey = RegExp(r'^[A-Za-z_][\w-]*\s*:');

/// The index of a `---` that opens front matter within [_maxNoteLines] of
/// [start], with no heading above it and a `key:` line below; else [start].
int _frontMatterBelowNote(List<String> lines, int start) {
  final int last = start + _maxNoteLines;
  for (int i = start; i <= last && i < lines.length - 1; i++) {
    final String t = lines[i].trim();
    if (t.startsWith('#')) {
      return start;
    }
    if (t == '---' && i > start) {
      return _yamlKey.hasMatch(lines[i + 1].trim()) ? i : start;
    }
  }
  return start;
}

bool _isLeadingStray(String line) {
  final String t = line.trim().toLowerCase();
  return t.isEmpty ||
      t == 'markdown' ||
      t == '```' ||
      t == '```markdown' ||
      t == '```md';
}

bool _isTrailingStray(String line) =>
    line.trim().isEmpty || line.trim() == '```' || _caution.hasMatch(line);

Entry _parse(String source, String id) {
  final List<ParseWarning> warnings = <ParseWarning>[];
  final FrontMatter fm = splitFrontMatter(cleanLines(source, warnings));
  if (fm.error != null) {
    warnings.add(ParseWarning(ParseWarningKind.invalidFrontMatter, fm.error));
  } else if (!fm.isPresent) {
    warnings.add(const ParseWarning(ParseWarningKind.missingFrontMatter));
  }
  final Map<String, Object?> data = fm.data ?? const <String, Object?>{};

  String type = '${data['type'] ?? ''}'.trim().toLowerCase();
  if (type.isEmpty) {
    type = _defaultType;
    warnings.add(const ParseWarning(ParseWarningKind.missingType));
  }
  final String pos = '${data['part_of_speech'] ?? ''}'.trim();

  // `word: hungry` names the entry when the heading is a page title
  // (`# THE HUNGRY CONTINUUM`).
  final String word = '${data['word'] ?? data['word_core'] ?? ''}'.trim();
  final (String? h1, List<Section> body) = _body(
    _markPlainTitle(fm.body, id, word),
    id,
    word,
  );
  final List<Section> sections = _foldContinuumTiers(body);
  // `# abuse — the repeated violation…`: the word, then a one-line gloss.
  final List<String> h1Parts = (h1 ?? '').split(_titleGloss);
  String title = h1Parts.first.trim();
  final String? gloss = h1Parts.length > 1
      ? h1Parts.sublist(1).join(' — ').trim()
      : null;
  // `word_core: arfarfanarf` under `## ARFARFAN'ARF` keeps the heading.
  if (word.isNotEmpty && normalizeKey(title) != normalizeKey(word)) {
    title = word;
  } else if (title.isEmpty) {
    title = _titleFromId(id);
    warnings.add(const ParseWarning(ParseWarningKind.missingTitle));
  }

  final Section? defSection = _firstSection(sections, definitionAliases);
  if (defSection == null) {
    warnings.add(const ParseWarning(ParseWarningKind.missingDefinition));
  }
  // No Definition section (framework and collection files): the heading's
  // gloss, else the file's first paragraph, so the page shows its own text.
  final String? definition =
      _leadText(defSection?.rawBody)?.replaceFirst(_levelLabel, '') ??
      (gloss == null || gloss.isEmpty ? null : gloss) ??
      _leadText(sections.isEmpty ? null : sections.first.rawBody);

  return Entry(
    id: id,
    title: title,
    type: type,
    tags: _tags(data['tags']),
    isProperNoun: _bool(data['is_proper_noun']),
    partOfSpeech: pos.isNotEmpty ? pos : _posFromLead(sections, title),
    definition: definition,
    related:
        _firstSection(sections, relatedAliases)?.allLinks ?? const <LinkRef>[],
    sections: sections,
    extra: <String, Object?>{
      for (final e in data.entries)
        if (!_knownKeys.contains(e.key)) e.key: e.value,
    },
    warnings: warnings,
  );
}

/// No `part_of_speech:`: the `*epicheirema (noun), plural: …*` line under
/// the title, or the G-series `*noun* · /ipa/ · …` line.
String? _posFromLead(List<Section> sections, String title) {
  if (sections.isEmpty || sections.first.heading.isNotEmpty) {
    return null;
  }
  final String lead = sections.first.rawBody.trim();
  final RegExpMatch? m =
      RegExp(
        '^[*_\\s]*${RegExp.escape(title)}[*_\\s]*\\(([^)]{1,30})\\)',
        caseSensitive: false,
      ).firstMatch(lead) ??
      _posBeforeSeparator.firstMatch(lead);
  return m?.group(1)!.trim();
}

/// `*noun* · …`, `*noun, verb* · …`, `*noun phrase (Spanish)* · …`: a short
/// italic word group, then a `·`/`•`/`|` separator.
final RegExp _posBeforeSeparator = RegExp(
  r'^[*_]+([a-z][a-z ,./()-]{0,39}?)[*_]+[ \t]*[·•|]',
  caseSensitive: false,
);

/// `Elementary Definition: ` before the first of four numbered definitions.
final RegExp _levelLabel = RegExp(
  r'^(?:elementary|simple)(?: definition)?:\s*',
  caseSensitive: false,
);

/// A spaced em or en dash after the word starts a gloss, not the title.
final RegExp _titleGloss = RegExp(r'\s+[—–]\s+');

String _titleFromId(String id) => id.replaceAll('-', ' ');

/// `pulchritude` typed with no `##` above `###` sections (GitHub edits): the
/// first line is the title when it is the file's own word.
List<String> _markPlainTitle(List<String> lines, String id, String word) {
  final int first = lines.indexWhere((String l) => l.trim().isNotEmpty);
  if (first < 0) {
    return lines;
  }
  final String key = normalizeKey(MarkdownText.toPlain(lines[first]));
  if (key.isEmpty || (key != normalizeKey(id) && key != normalizeKey(word))) {
    return lines;
  }
  final List<int> levels = _headingLevels(lines);
  if (!levels.contains(3) || levels.contains(1) || levels.contains(2)) {
    return lines;
  }
  return <String>[...lines]..[first] = '## ${lines[first].trim()}';
}

/// The level of each heading in order; headings inside code fences don't count.
List<int> _headingLevels(List<String> lines) {
  final List<int> levels = <int>[];
  bool fenced = false;
  for (final String line in lines) {
    final String t = line.trimLeft();
    if (t.startsWith('```') || t.startsWith('~~~')) {
      fenced = !fenced;
    } else if (!fenced) {
      final RegExpMatch? h = _heading.firstMatch(line);
      if (h != null) levels.add(h.group(1)!.length);
    }
  }
  return levels;
}

/// The H1 (plain text) and the sections, in order. Headings inside code
/// fences are content.
(String?, List<Section>) _body(List<String> lines, String id, String word) {
  String? title;
  // No `#` title but `## epicheirema` names the file: that is the title and
  // its `###` headings are the sections, one level up.
  int shift = 0;
  final List<Section> sections = <Section>[];
  _SectionBuilder top = _SectionBuilder('', 2);
  _SectionBuilder? sub;
  bool inFence = false;

  void closeSub() {
    if (sub != null) {
      top.subsections.add(sub!.build());
      sub = null;
    }
  }

  void closeTop() {
    closeSub();
    if (top.heading.isNotEmpty || !top.isBlank) {
      sections.add(top.build());
    }
  }

  final List<String> all = <String>[
    for (final String l in lines) ..._obsidianLines(l),
  ];
  // One `##` above `###` sections is the title even when its spelling
  // differs from the file name (`## aspersion` in `aspersions.md`). Raw
  // lines: the Morse / translations dropdowns become `##` headings above.
  final List<int> levels = _headingLevels(lines);
  final bool soleH2 =
      !levels.contains(1) &&
      levels.where((int l) => l == 2).length == 1 &&
      levels.contains(3);

  for (final String line in all) {
    final String trimmed = line.trimLeft();
    if (trimmed.startsWith('```') || trimmed.startsWith('~~~')) {
      inFence = !inFence;
    } else if (!inFence) {
      final RegExpMatch? m = _heading.firstMatch(line);
      if (m != null) {
        final String text = MarkdownText.toPlain(m.group(2)!);
        if (title == null &&
            sections.isEmpty &&
            top.heading.isEmpty &&
            m.group(1)!.length == 2 &&
            // `## ARFARFAN'ARF` in `arfarfan-arf.md`: the front-matter word.
            (soleH2 ||
                normalizeKey(text) == normalizeKey(id) ||
                (word.isNotEmpty &&
                    normalizeKey(text) == normalizeKey(word)))) {
          title = text;
          shift = 1;
          continue;
        }
        final int level = m.group(1)!.length - shift;
        if (level == 1 && title == null) {
          title = text;
          continue;
        }
        if (level <= 2) {
          closeTop();
          top = _SectionBuilder(text, 2);
          continue;
        }
        closeSub();
        sub = _SectionBuilder(text, level);
        continue;
      }
    }
    (sub ?? top).lines.add(line);
  }
  closeTop();
  return (title, sections);
}

final RegExp _rung = RegExp(r'^\(?\d{1,2}[.)]\s*\S');

/// Under a `## word` title the ladder's tiers are `###` headings, so they
/// parse as sections after an empty `## … Continuum (1 – 15 Matrix)` one.
/// Puts them back under it as subsections: the sections right after it
/// that hold rungs (`**1. peckish**`), the same shape as a seed file.
List<Section> _foldContinuumTiers(List<Section> sections) {
  final List<Section> out = <Section>[];
  for (int i = 0; i < sections.length; i++) {
    final Section s = sections[i];
    if (s.subsections.isNotEmpty ||
        !kContinuumMatrixHeading.hasMatch(normalizeHeading(s.heading))) {
      out.add(s);
      continue;
    }
    final List<Section> tiers = <Section>[];
    while (i + 1 < sections.length &&
        sections[i + 1].blocks.any((b) => _rung.hasMatch(b.plainText))) {
      tiers.add(sections[++i]);
    }
    out.add(
      tiers.isEmpty
          ? s
          : Section(
              heading: s.heading,
              level: s.level,
              rawBody: s.rawBody,
              subsections: List<Section>.unmodifiable(tiers),
              links: s.links,
            ),
    );
  }
  return out;
}

final RegExp _boldLabel = RegExp(r'^\*\*([^*]+?)\*\*:?[ \t]*(.*)$');
final RegExp _summary = RegExp(
  r'^\s*<summary>(.*?)</summary>\s*$',
  caseSensitive: false,
);
final RegExp _details = RegExp(r'^\s*</?details>\s*$', caseSensitive: false);
final RegExp _callout = RegExp(r'^\s*>\s*\[![\w-]+\][-+]?\s*(.+)$');

/// The client's Obsidian markup as plain sections: a paragraph opening with
/// a bold [inlineSectionLabels] label, a `<details><summary>` dropdown and a
/// `> [!info]- Title` callout each start a `##` section.
List<String> _obsidianLines(String line) {
  if (_details.hasMatch(line)) {
    return const <String>[''];
  }
  final RegExpMatch? m = _summary.firstMatch(line) ?? _callout.firstMatch(line);
  if (m != null) {
    return <String>['## ${MarkdownText.toPlain(m.group(1)!)}'];
  }
  final RegExpMatch? b = _boldLabel.firstMatch(line.trim());
  if (b != null &&
      inlineSectionLabels.contains(normalizeHeading(b.group(1)!))) {
    final String rest = b.group(2)!.trim();
    return <String>['## ${b.group(1)!.trim()}', if (rest.isNotEmpty) rest];
  }
  return <String>[line];
}

class _SectionBuilder {
  _SectionBuilder(this.heading, this.level);

  final String heading;
  final int level;
  final List<String> lines = <String>[];
  final List<Section> subsections = <Section>[];

  bool get isBlank =>
      subsections.isEmpty && lines.every((l) => l.trim().isEmpty);

  Section build() {
    final String body = lines.join('\n').trim();
    return Section(
      heading: heading,
      level: level,
      rawBody: body,
      subsections: List<Section>.unmodifiable(subsections),
      links: MarkdownText.links(body),
    );
  }
}

Section? _firstSection(List<Section> sections, Set<String> aliases) {
  for (final Section s in sections) {
    if (aliases.contains(normalizeHeading(s.heading))) {
      return s;
    }
  }
  return null;
}

/// A heading mark with no words: a stray `###`.
final RegExp _bareHeading = RegExp(r'^[ \t]*#{1,6}[ \t]*$');

/// The first paragraph, or the first item when the body opens with a list,
/// as plain text. Null when there is none.
String? _leadText(String? body) {
  if (body == null) {
    return null;
  }
  final List<String> lead = <String>[];
  for (final String line in body.split('\n')) {
    final bool blank =
        line.trim().isEmpty ||
        _rule.hasMatch(line) ||
        _bareHeading.hasMatch(line);
    if (lead.isEmpty) {
      if (blank) {
        continue;
      }
      lead.add(line);
      if (_listItem.hasMatch(line)) {
        break;
      }
      continue;
    }
    if (blank || _listItem.hasMatch(line) || _heading.hasMatch(line)) {
      break;
    }
    lead.add(line);
  }
  final String plain = MarkdownText.toPlain(lead.join('\n'));
  return plain.isEmpty ? null : plain;
}

List<String> _tags(Object? raw) {
  final Iterable<Object?> items = switch (raw) {
    final List<Object?> list => list,
    final String s => s.split(RegExp(r'[,\s]+')),
    null => const <Object?>[],
    final other => <Object?>[other],
  };
  return <String>{
    for (final item in items)
      if ('${item ?? ''}'.trim().replaceFirst(RegExp('^#+'), '')
          case final String tag when tag.isNotEmpty)
        tag.toLowerCase(),
  }.toList(growable: false);
}

bool _bool(Object? raw) => switch (raw) {
  final bool b => b,
  final String s => s.trim().toLowerCase() == 'true',
  _ => false,
};
