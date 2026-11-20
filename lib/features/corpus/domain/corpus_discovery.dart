// Which root files are word entries: the one rule shared by the build's
// corpus sync, the word funnel and its library scan. Pure Dart.

import 'package:lexomasticon/core/markdown/entry_parser.dart';
import 'package:lexomasticon/core/markdown/front_matter.dart';
import 'package:lexomasticon/features/corpus/domain/corpus_import.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';

final List<RegExp> _denied = <RegExp>[
  RegExp(
    r'^(README|TEMPLATE|CLAUDE|PROJECT_CONTEXT)\.md$',
    caseSensitive: false,
  ),
  // The client's template doc, under any name (e.g. Lexomasticon-entry-template.md).
  RegExp(r'template\.md$', caseSensitive: false),
  RegExp(r'^test-file-.*\.md$', caseSensitive: false),
  RegExp(r'^text-file-.*\.md$', caseSensitive: false),
];

/// A name the corpus can hold: not hidden, `.md` (or a common slip: `,md`,
/// `.MD`, `.markdown`, no extension) and not a project doc or test file.
bool isCorpusFileName(String name) =>
    !name.startsWith('.') &&
    (kMarkdownExtension.hasMatch(name) || !name.contains('.')) &&
    !isDeniedCorpusName(name);

/// README, the template doc and the client's test files.
bool isDeniedCorpusName(String name) => _denied.any((r) => r.hasMatch(name));

/// An entry's text: front matter with a `type:` key, or no front matter and
/// a Dense Obsidian / headed entry label (`**Etymology**`, `### etymology`).
bool isCorpusSource(String source) {
  final FrontMatter fm = splitFrontMatter(cleanLines(source));
  return fm.data?.containsKey('type') ??
      (!fm.isPresent && kEntryLabel.hasMatch(source));
}
