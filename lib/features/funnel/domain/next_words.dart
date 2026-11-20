// Self-seeding: the words the library mentions but doesn't have yet, as the
// author's next list for Copilot. Pure Dart.

import 'package:lexomasticon/core/markdown/section_aliases.dart';
import 'package:lexomasticon/core/markdown/section_reading.dart';
import 'package:lexomasticon/features/corpus/domain/corpus_index.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/funnel/domain/funnel_checks.dart';

/// Used when `funnel/settings.md` sets no limit. Gerard may change it.
const int kDefaultNextListLimit = 50;

final RegExp _limit = RegExp(
  r'next[- ]list limit\s*:\s*(\d+)',
  caseSensitive: false,
);

/// The per-run limit from `funnel/settings.md`.
int nextListLimit(String settings) =>
    int.tryParse(_limit.firstMatch(settings)?.group(1) ?? '') ??
    kDefaultNextListLimit;

final RegExp _listSplit = RegExp(r'\s*[•·,;]\s*|\n');
final RegExp _strip = RegExp(r'^[\s*_\-\[\]]+|[\s*_\[\].]+$');

/// Synonyms, antonyms, continuum words and related links of [entries] with
/// no entry yet ([known] says which have one), in order, each once, at most
/// [limit].
List<String> nextWords(
  Iterable<Entry> entries,
  bool Function(String key) known,
  int limit,
) {
  final Map<String, String> out = <String, String>{};
  void add(String word, Set<String> self) {
    final String w = word.replaceAll(_strip, '').trim();
    final String key = normalizeKey(w);
    if (out.length >= limit ||
        key.isEmpty ||
        w.length > 40 ||
        w.contains(':') ||
        self.contains(key) ||
        known(key)) {
      return;
    }
    out.putIfAbsent(key, () => w);
  }

  for (final Entry e in entries) {
    final Set<String> self = <String>{
      normalizeKey(e.id),
      normalizeKey(e.title),
    };
    final List<Section> sections = allSections(e);
    for (final Section s in sections) {
      final String h = normalizeHeading(s.heading);
      if (h == 'synonyms' || h == 'antonyms') {
        for (final b in s.blocks) {
          for (final String w in b.plainText.split(_listSplit)) {
            add(w, self);
          }
        }
      }
    }
    for (final Section s in sections) {
      if (roleOf(s) == SectionRole.continuumTrail) {
        for (final ContinuumStop stop in continuumLine(s, e)) {
          add(stop.link.target, self);
        }
      }
    }
    for (final Section s in sections) {
      if (relatedAliases.contains(normalizeHeading(s.heading))) {
        for (final LinkRef l in s.allLinks) {
          add(l.target.split('#').first, self);
        }
      }
    }
  }
  return out.values.toList(growable: false);
}

String nextWordsMarkdown(List<String> words) {
  final StringBuffer b = StringBuffer(
    '# Next words\n\n'
    'Words your entries mention that have no entry yet. Write them in '
    'Copilot with funnel/COPILOT-PROMPT.md and upload them to funnel/inbox.\n\n',
  );
  for (final String w in words) {
    b.writeln('- $w');
  }
  return '$b';
}
