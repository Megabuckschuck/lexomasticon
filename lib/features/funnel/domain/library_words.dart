// Every word in the library with its one-line meaning, so Gerard can build
// his own Extras pages from it (e.g. all words ending in -phobia). Pure Dart.

import 'package:lexomasticon/features/corpus/domain/corpus_index.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';

/// Longest meaning kept on a line; a longer one is cut at a word boundary.
const int kLibraryMeaningMax = 140;

final RegExp _firstSentence = RegExp(r'^(.+?[.!?])(?:\s|$)');

String _meaning(String? definition) {
  final String d = (definition ?? '').replaceAll(RegExp(r'\s+'), ' ').trim();
  final String one = _firstSentence.firstMatch(d)?.group(1) ?? d;
  if (one.length <= kLibraryMeaningMax) {
    return one;
  }
  final int cut = one.lastIndexOf(' ', kLibraryMeaningMax);
  return '${one.substring(0, cut > 0 ? cut : kLibraryMeaningMax)}…';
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
    'its one-line meaning. The funnel keeps this list up to date. Give it to '
    'Copilot to build an Extras page, for example: "make an Extras page that '
    'lists every word ending in -phobia from this list, sorted into a grid".'
    '\n\n',
  );
  for (final Entry e in words) {
    final String m = _meaning(e.definition);
    b.writeln(m.isEmpty ? '- ${e.title}' : '- ${e.title}: $m');
  }
  return '$b';
}
