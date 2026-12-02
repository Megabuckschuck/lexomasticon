// How With The Works reads each section: its role, labelled rows, link rows,
// definition levels and the Continuum Trail. Pure Dart; never throws.

import 'package:lexomasticon/core/markdown/section_aliases.dart';
import 'package:lexomasticon/features/corpus/domain/blocks.dart';
import 'package:lexomasticon/features/corpus/domain/corpus_index.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';

enum SectionRole {
  etymology,
  definitions,
  usage,
  morse,
  translations,
  continuumTrail,
  wordList,
  seedContinuum,
  generic,
}

/// Headings per role, matched after [normalizeHeading]. Anything else is
/// [SectionRole.generic] and is shown as written.
const Map<SectionRole, Set<String>> roleAliases = <SectionRole, Set<String>>{
  SectionRole.etymology: <String>{'etymology'},
  SectionRole.definitions: <String>{
    ...definitionAliases,
    'the four core definitions',
    'core definitions',
    'four definitions',
  },
  SectionRole.usage: <String>{
    'usage',
    'usage contexts',
    'usage and contextual application',
    'usage sentences',
    'usage examples',
    'examples',
  },
  SectionRole.morse: <String>{'morse code', 'morse'},
  SectionRole.translations: <String>{
    'translations',
    'global translations',
    'universal translations',
  },
  SectionRole.continuumTrail: <String>{
    'continuum trail',
    'the continuum trail',
    'lexomasticon continuum',
  },
  SectionRole.wordList: <String>{'synonyms', 'antonyms', 'rhyming words'},
  SectionRole.seedContinuum: <String>{
    'seed continuum',
    'the seed continuum',
    'continuum',
    'continuum matrix',
    'the continuum matrix',
    'active continuum matrix',
    'the active continuum matrix',
  },
};

final RegExp _trailingNote = RegExp(r'\s*\([^()]*\)$');

SectionRole roleOf(Section section) {
  final String h = normalizeHeading(section.heading);
  // `Global Translations (21 Languages)` is still the translations section.
  final String bare = h.replaceFirst(_trailingNote, '');
  for (final MapEntry<SectionRole, Set<String>> e in roleAliases.entries) {
    if (e.value.contains(h) || e.value.contains(bare)) {
      return e.key;
    }
  }
  return kContinuumMatrixHeading.hasMatch(h)
      ? SectionRole.seedContinuum
      : SectionRole.generic;
}

/// The heading as written, minus a leading `1.` / `1)` and a trailing `:`.
String displayHeading(String heading) => heading
    .trim()
    .replaceFirst(RegExp(r'^\d+[.)]\s*'), '')
    .replaceFirst(RegExp(r'\s*:$'), '');

/// The four definition levels, in matrix order.
enum DefinitionLevel { elementary, standard, advanced, lexomasticon }

final RegExp _levelHeading = RegExp(
  r'^(elementary|simple|standard|advanced|lexomasticon)(?: definition)?$',
);

/// The level a section heading names (`## Advanced Definition`), or null.
DefinitionLevel? levelOf(Section section) {
  final RegExpMatch? m = _levelHeading.firstMatch(
    normalizeHeading(section.heading),
  );
  return switch (m?.group(1)) {
    'elementary' || 'simple' => DefinitionLevel.elementary,
    'standard' => DefinitionLevel.standard,
    'advanced' => DefinitionLevel.advanced,
    'lexomasticon' => DefinitionLevel.lexomasticon,
    _ => null,
  };
}

/// A `Label: text` row (definitions, usage, translations).
class LabelledRow {
  const LabelledRow(this.label, this.runs);

  final String label;
  final List<MdRun> runs;

  String get text => runs.map((r) => r.text).join();
}

final RegExp _plainLabel = RegExp(r'^([^:]{1,40}):\s+');

/// [block] as a labelled row when it opens with a bold label
/// (`**Latin:** x`, `**Latin**: x`) or a short `Label: ` prefix; else null.
LabelledRow? labelledRow(MdBlock block) {
  final List<MdRun> runs = block.runs;
  if (runs.isEmpty || runs.first.link != null) {
    return null;
  }
  final MdRun first = runs.first;
  if (first.bold) {
    String label = first.text.trim();
    List<MdRun> rest = runs.sublist(1);
    if (label.endsWith(':')) {
      label = label.substring(0, label.length - 1).trim();
    } else if (rest.isNotEmpty &&
        rest.first.link == null &&
        rest.first.text.trimLeft().startsWith(':')) {
      rest = <MdRun>[
        _retext(rest.first, rest.first.text.trimLeft().substring(1)),
        ...rest.skip(1),
      ];
    } else {
      return null;
    }
    return label.isEmpty ? null : LabelledRow(label, _trimStart(rest));
  }
  final RegExpMatch? m = _plainLabel.firstMatch(first.text);
  if (m == null) {
    return null;
  }
  return LabelledRow(m.group(1)!.trim(), <MdRun>[
    ..._trimStart(<MdRun>[_retext(first, first.text.substring(m.end))]),
    ...runs.skip(1),
  ]);
}

/// Every block as a labelled row, or null when any block isn't one.
List<LabelledRow>? labelledRows(List<MdBlock> blocks) {
  if (blocks.isEmpty) {
    return null;
  }
  final List<LabelledRow> rows = <LabelledRow>[];
  for (final MdBlock b in blocks) {
    final LabelledRow? row = labelledRow(b);
    if (row == null) {
      return null;
    }
    rows.add(row);
  }
  return rows;
}

final RegExp _separator = RegExp(r'^[\s,;•·|/→>\-–—]*$');

/// The links when [blocks] hold nothing but links and separators
/// (`* [[a]]` lists, `[[a]], [[b]]`, `[[a]] • [[b]]`); else null.
List<LinkRef>? linkRow(List<MdBlock> blocks) {
  final List<LinkRef> links = <LinkRef>[];
  for (final MdBlock b in blocks) {
    for (final MdRun r in b.runs) {
      if (r.link != null) {
        links.add(r.link!);
      } else if (!_separator.hasMatch(r.text)) {
        return null;
      }
    }
  }
  return links.isEmpty ? null : links;
}

final RegExp _dot = RegExp(r'\s*[•·]\s*');

/// A word list's words: its links, or a plain `a • b • c` line split into
/// words that open like links.
List<LinkRef>? wordLinks(List<MdBlock> blocks) {
  final List<LinkRef>? links = linkRow(blocks);
  if (links != null || blocks.length != 1) {
    return links;
  }
  final MdBlock b = blocks.single;
  if (b.runs.any((r) => r.link != null) || !_dot.hasMatch(b.plainText)) {
    return null;
  }
  return <LinkRef>[
    for (final String w in b.plainText.split(_dot))
      if (w.trim().isNotEmpty) LinkRef(w.trim(), w.trim()),
  ];
}

final RegExp _morseCode = RegExp(r'^[.·\-−–—_]+$');

/// Morse as (letter, code) pairs when the section holds a line of letters
/// and a line of as many codes (`E P I C …` over `. .--. .. -.-. …`).
List<(String, String)>? morsePairs(Section section) {
  // By line, not block: the letters and codes may sit on adjacent lines.
  final List<List<String>> rows = <List<String>>[
    for (final String l in _lines(section)) l.split(RegExp(r'\s+')),
  ];
  for (int i = 0; i + 1 < rows.length; i++) {
    final List<String> letters = rows[i];
    final List<String> codes = rows[i + 1];
    if (letters.length == codes.length &&
        letters.every((l) => l.runes.length == 1) &&
        codes.every(_morseCode.hasMatch)) {
      return <(String, String)>[
        for (int j = 0; j < letters.length; j++) (letters[j], codes[j]),
      ];
    }
  }
  return null;
}

final RegExp _dotRow = RegExp(r'^([^•·:]{1,40}?)\s*[•·]\s*(.+)$');

/// `Mandarin • 论证结构` lines as labelled rows, one per line; null unless
/// every line is one.
List<LabelledRow>? dotRows(Section section) {
  final List<LabelledRow> rows = <LabelledRow>[];
  for (final String l in _lines(section)) {
    final RegExpMatch? m = _dotRow.firstMatch(l);
    if (m == null) {
      return null;
    }
    rows.add(LabelledRow(m.group(1)!, <MdRun>[MdRun(m.group(2)!.trim())]));
  }
  return rows.isEmpty ? null : rows;
}

List<String> _lines(Section section) => <String>[
  for (final String l in section.rawBody.split('\n'))
    if (l.trim().isNotEmpty) l.trim(),
];

/// One rung of a 1–15 Seed Continuum: `* 13. ultimatum (baseline anchor: …)`.
class ContinuumStep {
  const ContinuumStep(
    this.rank,
    this.word,
    this.note, {
    this.seed = false,
    this.tier,
  });

  final int rank;
  final String word;
  final String? note;

  /// The calibration anchor: the entry's own word or a `baseline anchor`.
  final bool seed;

  /// The tier heading this rung opens (`LOW TIER: …`), on its first rung.
  final String? tier;

  @override
  String toString() => '$rank ${seed ? '*$word*' : word}';
}

final RegExp _step = RegExp(
  r'^\(?(\d{1,2})[.)]\s*([^()]+?)\s*(?:\((.*)\))?\s*$',
);
final RegExp _hoverTag = RegExp(r'\^hover-\d+');
final RegExp _mathText = RegExp(r'\$\$\{?\\text\{(.*?)\}\}?\$\$', dotAll: true);
final RegExp _wrapped = RegExp(r'^\((.*)\)$');
final RegExp _anchorNote = RegExp(r'^\s*baseline anchor', caseSensitive: false);
final RegExp _unpopulated = RegExp(r'unpopulated', caseSensitive: false);

/// The rungs written in [section] and its tier subsections, in file order;
/// null when there are none. A rung with no `(note)` takes the line under
/// it (`Somatic Weight: …`), label dropped; `[UNPOPULATED]` rungs stay out.
/// Also reads `(1) peckish` / `^hover-1` / `$$\text{Label: note}$$` rungs.
List<ContinuumStep>? continuumSteps(Section section, Entry current) {
  final Set<String> self = <String>{
    normalizeKey(current.id),
    normalizeKey(current.title),
  };
  final List<ContinuumStep> steps = <ContinuumStep>[];
  for (final (String? tier, List<MdBlock> blocks) in <(String?, List<MdBlock>)>[
    (null, section.blocks),
    for (final sub in section.subsections) (sub.heading, sub.blocks),
  ]) {
    String? pendingTier = tier;
    final List<String> texts = <String>[
      for (final MdBlock b in blocks) _rungText(b),
    ];
    for (int i = 0; i < texts.length; i++) {
      final RegExpMatch? m = _step.firstMatch(texts[i]);
      if (m == null) {
        continue;
      }
      final String word = m.group(2)!.trim();
      if (_unpopulated.hasMatch(word)) {
        continue;
      }
      String? note = m.group(3)?.trim();
      int next = i + 1;
      while (next < texts.length && texts[next].isEmpty) {
        next++;
      }
      if (note == null &&
          next < texts.length &&
          _step.firstMatch(texts[next]) == null) {
        final String t = texts[next];
        note = (_wrapped.firstMatch(t)?.group(1) ?? t).replaceFirst(
          _plainLabel,
          '',
        );
      }
      steps.add(
        ContinuumStep(
          int.parse(m.group(1)!),
          word,
          note,
          seed:
              _anchorNote.hasMatch(note ?? '') ||
              self.contains(normalizeKey(word)),
          tier: pendingTier,
        ),
      );
      pendingTier = null;
    }
  }
  return steps.isEmpty ? null : steps;
}

/// [b]'s text with `^hover-n` tags dropped and `$$\text{Label: note}$$`
/// turned into `(note)`.
String _rungText(MdBlock b) => b.plainText
    .replaceAll(_hoverTag, '')
    .replaceAllMapped(
      _mathText,
      (Match m) => '(${m[1]!.trim().replaceFirst(_plainLabel, '')})',
    )
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// One stop of the Continuum Trail.
class TrailToken {
  const TrailToken(this.label, this.link, {this.active = false});

  final String label;

  /// What a tap looks up. Plain-text trails use the label.
  final LinkRef link;

  /// The entry's own word (the active seed): shown bold, not tappable.
  final bool active;

  @override
  bool operator ==(Object other) =>
      other is TrailToken &&
      other.label == label &&
      other.link == link &&
      other.active == active;

  @override
  int get hashCode => Object.hash(label, link, active);

  @override
  String toString() => active ? '*$label*' : label;
}

final RegExp _arrows = RegExp(r'\s*(?:─+►|►|-+>|=>|→)\s*');
final RegExp _seedNote = RegExp(r'\(\s*active seed\s*\)', caseSensitive: false);
final RegExp _tokenTrim = RegExp(r'^[\s\[\]*_]+|[\s\[\]*_]+$');

/// `(7) Hungry` in the Epicheirema template: the rank is shown, not looked up.
final RegExp _rankPrefix = RegExp(r'^\((\d{1,2})\)\s*');

/// One stop of a continuum line, with the rank the template gives it.
class ContinuumStop {
  const ContinuumStop(this.rank, this.link, this.label, {this.seed = false});

  /// `7` for `(7) Hungry`; null when the line has no ranks.
  final int? rank;
  final LinkRef link;
  final String label;

  /// The entry's own word.
  final bool seed;
}

/// A rank right before a link: `(7) ` or `**(7) ` at the end of the text.
final RegExp _rankBefore = RegExp(r'\((\d{1,2})\)[\s*_]*$');

/// The trail's stops in order, each with its rank. Links when the trail uses
/// `[[links]]`; otherwise the text split on its arrows (`->`, `→`, `──►`,
/// `=>`). Shared by The Works (tokens) and the word funnel (seed rank).
List<ContinuumStop> continuumLine(Section section, Entry current) {
  final Set<String> self = <String>{
    normalizeKey(current.id),
    normalizeKey(current.title),
  };
  final List<MdRun> runs = <MdRun>[for (final b in section.blocks) ...b.runs];
  final List<ContinuumStop> stops = <ContinuumStop>[];
  if (runs.any((r) => r.link != null)) {
    for (final MdBlock b in section.blocks) {
      final StringBuffer before = StringBuffer();
      bool linked = false;
      for (final MdRun r in b.runs) {
        if (r.link case final LinkRef link) {
          final String? rank = _rankBefore.firstMatch('$before')?.group(1);
          stops.add(
            ContinuumStop(
              rank == null ? null : int.parse(rank),
              link,
              r.text,
              seed: self.contains(normalizeKey(link.target)),
            ),
          );
          before.clear();
          linked = true;
        } else {
          before.write(r.text);
        }
      }
      // A bullet with no link (`* **(7) gamut**`): the seed, as plain text.
      final String text = '$before'.replaceAll(_tokenTrim, '');
      final RegExpMatch? m = linked ? null : _rankPrefix.firstMatch(text);
      if (m != null) {
        final String word = text.substring(m.end).trim();
        if (word.isNotEmpty) {
          stops.add(
            ContinuumStop(
              int.parse(m[1]!),
              LinkRef(word, word),
              word,
              seed: self.contains(normalizeKey(word)),
            ),
          );
        }
      }
    }
    return stops;
  }
  // One line per block; a line break continues the trail.
  final String text = <String>[
    for (final b in section.blocks) b.runs.map((r) => r.text).join(),
  ].join(' → ');
  for (final String part in text.split(_arrows)) {
    final bool marked = _seedNote.hasMatch(part);
    final String label = part
        .replaceAll(_seedNote, '')
        .replaceAll(_tokenTrim, '')
        .trim();
    if (label.isEmpty) {
      continue;
    }
    final String? rank = _rankPrefix.firstMatch(label)?.group(1);
    final String word = label.replaceFirst(_rankPrefix, '');
    stops.add(
      ContinuumStop(
        rank == null ? null : int.parse(rank),
        LinkRef(word, label),
        label,
        seed: marked || self.contains(normalizeKey(word)),
      ),
    );
  }
  return stops;
}

/// The trail's stops for display: see [continuumLine].
List<TrailToken> continuumTokens(Section section, Entry current) =>
    <TrailToken>[
      for (final ContinuumStop s in continuumLine(section, current))
        TrailToken(s.label, s.link, active: s.seed),
    ];

MdRun _retext(MdRun r, String text) =>
    MdRun(text, bold: r.bold, italic: r.italic, link: r.link);

List<MdRun> _trimStart(List<MdRun> runs) {
  final List<MdRun> out = List<MdRun>.of(runs);
  while (out.isNotEmpty && out.first.link == null) {
    final String t = out.first.text.trimLeft();
    if (t.isNotEmpty) {
      out[0] = _retext(out.first, t);
      break;
    }
    out.removeAt(0);
  }
  return out;
}
