// One-off scan of the current library for the author to fix by hand:
// American spellings, and capitals that are not names (client 16 Nov).
// Report only: nothing is changed. Pure Dart.

import 'package:lexomasticon/features/corpus/domain/corpus_index.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/funnel/domain/british_spelling.dart';
import 'package:lexomasticon/features/funnel/domain/funnel_checks.dart';

typedef ScanSubject = ({String slug, Entry entry});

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
      body.writeln('- ${h.us} → ${h.uk}');
    }
    if (caps.isNotEmpty) {
      body.writeln('- capitals: ${caps.join(', ')}');
    }
    body.writeln();
  }
  final int n = words.length;
  return '# Library scan: American spellings and capitals\n\n'
      'A list to fix by hand in each word file; nothing has been changed. '
      '$spelling of $n words have American spellings; '
      '$capitals of $n words have capitals that are not names (in the '
      'lexical family links or the continuum line). If one of those is a '
      'name, add it to the Names line in funnel/settings.md.\n\n'
      '$body';
}
