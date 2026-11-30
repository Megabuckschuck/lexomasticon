// Checks files added on the iPad before they join the word library.
// Pure Dart (no Flutter imports), so it can be tested and run anywhere.

import 'package:lexomasticon/core/markdown/entry_parser.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/corpus/domain/versioning_trim.dart';

/// A file the user picked. [source] is null when it couldn't be read as text.
typedef PickedFile = ({String name, String? source});

enum ImportOutcome { added, updated, unchanged, rejected }

enum ImportProblem { unreadable, notMarkdown, notAnEntry }

/// One line of the import report.
class ImportItem {
  const ImportItem(this.name, this.outcome, {this.title, this.problem});

  /// The picked file's name.
  final String name;
  final ImportOutcome outcome;

  /// The word's title, when the file held a readable entry.
  final String? title;
  final ImportProblem? problem;
}

/// What an import did: one item per entry (or per rejected file), and the
/// sources to save, keyed by entry id.
class ImportPlan {
  const ImportPlan(this.items, this.writes);

  final List<ImportItem> items;
  final Map<String, String> writes;

  int count(ImportOutcome outcome) =>
      items.where((i) => i.outcome == outcome).length;
}

final RegExp _typeKey = RegExp(r'^\s*type\s*:', multiLine: true);

/// A `**Definitions**` / `**Etymology**` label line, or a `### etymology`
/// heading (marks doubled too: `### ### etymology`): the mark of an entry
/// written without front matter.
final RegExp kEntryLabel = RegExp(
  r'^(?:\*\*(?:definitions?|etymology)\*\*|#{2,6}(?:[ \t]+#{1,6})?\s*(?:definitions?|etymology)\s*$)',
  caseSensitive: false,
  multiLine: true,
);

final RegExp _heading = RegExp(r'^(#{1,6})\s+\S');

/// A line of a grouped word list (fails closed: anything else keeps the file
/// whole): a numbered group heading (`### 1. People`), a term bullet
/// (`* **Acarologist:** …`), a rule, a code fence or blank.
final RegExp _listLine = RegExp(
  r'^\s*(?:#{1,6}\s+\d+\.\s|[*+-]\s+\*\*[^*]+:\*\*\s|```\s*$|---\s*$|$)',
);

/// Splits a file holding several entries into one source per entry. Two
/// layouts are recognised:
/// - entries each opened by front matter with a `type:` key (checked first:
///   it still holds when an entry lost its heading marks);
/// - entries without front matter, each opened by a heading at the file's
///   title level (`## deception`), but only when every piece has its own
///   definitions or etymology, so word lists with `## 1. …` groups stay whole.
/// Text before the first entry stays with it (the parser treats it as a stray
/// note), except an intro with headings of its own (a grouped word list above
/// shallower entry headings), which is dropped. Anything else → `[source]`.
List<String> splitBulkFile(String source) {
  final List<String> lines = source.split('\n');
  final List<int> frontMatter = _frontMatterStarts(lines);
  if (frontMatter.length > 1) {
    return _chunks(lines, frontMatter);
  }
  // Heading levels in order of first use. The first is the file's title
  // level; a later one is tried only when shallower than all before it
  // (`### 1. Group` intro above `## word` entries), never deeper (an entry's
  // own `### etymology` sections).
  final Set<String> levels = <String>{
    for (final String l in lines)
      if (_heading.firstMatch(l)?.group(1) case final String hashes) hashes,
  };
  int shallowest = 7;
  for (final String level in levels) {
    if (level.length >= shallowest) {
      continue;
    }
    shallowest = level.length;
    final List<int> starts = <int>[
      for (int i = 0; i < lines.length; i++)
        if (_heading.firstMatch(lines[i])?.group(1) == level) i,
    ];
    if (starts.length < 2) {
      continue;
    }
    final List<String> lead = lines.sublist(0, starts.first);
    if (kEntryLabel.hasMatch(lead.join('\n'))) {
      continue;
    }
    final bool intro = lead.any(_heading.hasMatch);
    // Only a word list is dropped; a headed intro holding prose (notes,
    // provenance) keeps the file whole rather than lose it.
    if (intro && !lead.every(_listLine.hasMatch)) {
      continue;
    }
    final List<String> pieces = _chunks(
      intro ? lines.sublist(starts.first) : lines,
      <int>[for (final int s in starts) intro ? s - starts.first : s],
    );
    if (pieces.every(kEntryLabel.hasMatch)) {
      return pieces;
    }
  }
  return <String>[source];
}

List<int> _frontMatterStarts(List<String> lines) {
  final List<int> starts = <int>[];
  for (int i = 0; i < lines.length; i++) {
    if (lines[i].trim() != '---') {
      continue;
    }
    final int close = lines.indexWhere((l) => l.trim() == '---', i + 1);
    if (close < 0) {
      break;
    }
    if (_typeKey.hasMatch(lines.sublist(i + 1, close).join('\n'))) {
      starts.add(i);
      i = close;
    }
  }
  return starts;
}

/// The text from each start to the next; the first piece keeps any lead-in.
List<String> _chunks(List<String> lines, List<int> starts) {
  if (starts.length < 2) {
    return <String>[lines.join('\n')];
  }
  return <String>[
    for (int k = 0; k < starts.length; k++)
      lines
          .sublist(
            k == 0 ? 0 : starts[k],
            k + 1 < starts.length ? starts[k + 1] : lines.length,
          )
          .join('\n')
          .trim(),
  ];
}

/// Nothing usable: unreadable front matter, or neither front matter nor a
/// definition. Anything else imports, and missing parts get the Drought Flag.
bool _isEntry(Entry e) {
  bool has(ParseWarningKind k) => e.warnings.any((w) => w.kind == k);
  return !has(ParseWarningKind.parseError) &&
      !has(ParseWarningKind.invalidFrontMatter) &&
      !(has(ParseWarningKind.missingFrontMatter) &&
          has(ParseWarningKind.missingDefinition));
}

/// Decides what [picked] adds to the library. [saved] is the sources already
/// imported (id → source); [existingIds] is every id in the library now.
/// Never throws. A later file with the same id replaces an earlier one.
ImportPlan planImport(
  List<PickedFile> picked, {
  required Map<String, String> saved,
  required Set<String> existingIds,
}) {
  final List<ImportItem> items = <ImportItem>[];
  final Map<String, String> writes = <String, String>{};
  for (final PickedFile file in picked) {
    final String? source = file.source;
    if (source == null) {
      items.add(
        ImportItem(
          file.name,
          ImportOutcome.rejected,
          problem: ImportProblem.unreadable,
        ),
      );
      continue;
    }
    final String base = file.name.split('/').last;
    if (base.contains('.') && !kMarkdownExtension.hasMatch(base)) {
      items.add(
        ImportItem(
          file.name,
          ImportOutcome.rejected,
          problem: ImportProblem.notMarkdown,
        ),
      );
      continue;
    }
    final List<String> parts = splitBulkFile(source);
    for (final String raw in parts) {
      // Nothing after the versioning block (AI chatter), per entry.
      final String part = trimAfterVersioning(raw).text;
      Entry entry = parseEntry(part, fileName: base);
      if (parts.length > 1) {
        // Bulk file: each entry is named by its own title.
        entry = parseEntry(part, fileName: '${entry.title}.md');
      }
      if (!_isEntry(entry)) {
        items.add(
          ImportItem(
            file.name,
            ImportOutcome.rejected,
            problem: ImportProblem.notAnEntry,
          ),
        );
        continue;
      }
      final String? before = writes[entry.id] ?? saved[entry.id];
      final ImportOutcome outcome = before == part
          ? ImportOutcome.unchanged
          : (before != null || existingIds.contains(entry.id))
          ? ImportOutcome.updated
          : ImportOutcome.added;
      if (outcome != ImportOutcome.unchanged) {
        writes[entry.id] = part;
      }
      items.add(ImportItem(file.name, outcome, title: entry.title));
    }
  }
  return ImportPlan(List<ImportItem>.unmodifiable(items), writes);
}
