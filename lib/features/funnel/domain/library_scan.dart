// One-off scan of the current library for the author to fix by hand:
// American spellings, and capitals that are not names (client 16 Nov).
// Report only: nothing is changed. Pure Dart.

import 'package:lexomasticon/features/corpus/domain/corpus_index.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/funnel/domain/british_spelling.dart';
import 'package:lexomasticon/features/funnel/domain/funnel_checks.dart';

/// [source] is the file as written, for the line numbers in the report.
typedef ScanSubject = ({String slug, String source, Entry entry});

/// The 1-based lines of [source] where [word] appears (translations and
/// Morse blocks left out); case-insensitive when [anyCase].
List<int> _linesOf(String source, String word, {bool anyCase = false}) {
  final RegExp re = RegExp(
    '(?<![A-Za-z])${RegExp.escape(word)}(?![A-Za-z])',
    caseSensitive: !anyCase,
  );
  final List<String> lines = withoutForeignBlocks(source).split('\n');
  return <int>[
    for (int i = 0; i < lines.length; i++)
      if (re.hasMatch(lines[i])) i + 1,
  ];
}

String _where(List<int> lines) => switch (lines) {
  [] => '',
  [final int one] => 'line $one',
  _ => 'lines ${lines.join(', ')}',
};

/// [names]: names without an entry (`Names:` in `funnel/settings.md`);
/// proper nouns in the library are names already.
String libraryScanMarkdown(
  List<ScanSubject> words, {
  Iterable<String> names = const <String>[],
}) {
  final Set<String> known = <String>{
    ...names.map(normalizeKey),
    for (final ScanSubject w in words)
      if (w.entry.isProperNoun) ...<String>{
        normalizeKey(w.entry.id),
        normalizeKey(w.entry.title),
      },
  };
  final StringBuffer body = StringBuffer();
  int spelling = 0;
  int capitals = 0;
  for (final ScanSubject w in words) {
    final List<SpellingHit> us = americanSpellings(proseOf(w.entry));
    final List<String> caps = capitalsNotNames(w.entry, known.contains);
    if (us.isEmpty && caps.isEmpty) {
      continue;
    }
    if (us.isNotEmpty) {
      spelling++;
    }
    if (caps.isNotEmpty) {
      capitals++;
    }
    body.writeln('## ${w.slug}');
    for (final SpellingHit h in us) {
      final String at = _where(_linesOf(w.source, h.us, anyCase: true));
      body.writeln('- ${at.isEmpty ? '' : '$at: '}${h.us} → ${h.uk}');
    }
    if (caps.isNotEmpty) {
      final List<String> located = <String>[
        for (final String c in caps)
          switch (_where(_linesOf(w.source, c))) {
            '' => c,
            final String at => '$c ($at)',
          },
      ];
      body.writeln('- capitals: ${located.join(', ')}');
    }
    body.writeln();
  }
  final int n = words.length;
  return '# Library scan: American spellings and capitals\n\n'
      'A list to fix by hand in each word file; nothing has been changed. '
      'Line numbers are the lines of the word file as shown on GitHub. '
      '$spelling of $n words have American spellings; '
      '$capitals of $n words have capitals that are not names (in the '
      'lexical family links or the continuum line). If one of those is a '
      'name, add it to the Names line in funnel/settings.md.\n\n'
      '$body';
}
