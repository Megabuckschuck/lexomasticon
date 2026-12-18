// Every word in the library with its one-line meaning, so Gerard can build
// his own Extras pages from it (e.g. all words ending in -phobia). Pure Dart.

import 'package:lexomasticon/core/markdown/markdown_text.dart';
import 'package:lexomasticon/core/markdown/section_aliases.dart';
import 'package:lexomasticon/features/corpus/domain/corpus_index.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/funnel/domain/funnel_checks.dart';

/// `* **Elementary Definition:** text` (also unbulleted, unbolded, `Simple`),
/// with its wrapped lines, up to a blank line or the next bullet or level.
final RegExp _elementary = RegExp(
  r'^[\s*\-]*(?:elementary|simple)(?: definition)?\s*[*_]*\s*:\s*[*_]*\s*'
  r'([\s\S]+?)(?=\n\s*\n|\n\s*[*\-+]\s|\n[*_\s]*(?:standard|advanced|lexomasticon) definition|$(?![\s\S]))',
  caseSensitive: false,
  multiLine: true,
);

/// The next level's label, glued on when the levels sit in one paragraph.
final RegExp _nextLevel = RegExp(
  r'\s*[*_]*\s*(?:standard|advanced|lexomasticon) definition\s*[*_]*\s*:.*$',
  caseSensitive: false,
);

/// The Elementary line of the definitions section (Gerard's four-level
/// layout), else the parser's Surface definition.
String? _elementaryOf(Entry e) {
  for (final s in allSections(e)) {
    if (definitionAliases.contains(normalizeHeading(s.heading))) {
      final String? line = _elementary.firstMatch(s.rawBody)?.group(1);
      if (line != null) {
        return MarkdownText.toPlain(line);
      }
    }
  }
  return e.definition;
}

String _meaning(String? definition) {
  final String d = (definition ?? '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceFirst(_nextLevel, '')
      .trim();
  // The whole meaning on one line: a first-sentence or length cut drops it
  // for entries that open with background (gamp, hooliganism; Codex).
  return d;
}

/// `funnel/library-words.md`: each library word once (by [normalizeKey]),
/// A to Z ignoring case, as `- word: meaning`.
String libraryWordsMarkdown(Iterable<Entry> library) {
  final Map<String, Entry> byKey = <String, Entry>{};
  for (final Entry e in library) {
    byKey.putIfAbsent(normalizeKey(e.title), () => e);
  }
  final List<Entry> words = byKey.values.toList()
    ..sort(
      (Entry a, Entry b) =>
          a.title.toLowerCase().compareTo(b.title.toLowerCase()),
    );
  final StringBuffer b = StringBuffer(
    '# Library words\n\n'
    'Every word in your Lexomasticon (${words.length} words), A to Z, with '
    'its one-line meaning. The funnel updates this list each time it runs. Give it to '
    'Copilot to build an Extras page, for example: "make an Extras page that '
    'lists every word ending in -phobia from this list, sorted into a grid".'
    '\n\n',
  );
  for (final Entry e in words) {
    final String m = _meaning(_elementaryOf(e));
    // A title from front matter may hold a line break; keep one row per word.
    final String t = e.title.replaceAll(RegExp(r'\s+'), ' ').trim();
    b.writeln(m.isEmpty ? '- $t' : '- $t: $m');
  }
  return '$b';
}
