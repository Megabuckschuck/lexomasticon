// Search-as-you-type over the library (M8): the closest titles, entries whose
// meaning mentions the typed text, and near misses. Pure Dart.

import 'dart:math' as math;

import 'package:lexomasticon/core/markdown/section_aliases.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';

/// The titles around a typed word, alphabetical.
typedef ClosestWords = ({List<Entry> words, int closest});

const String _accented =
    'àáâãäåāăąçćčďèéêëēėęěğìíîïīłñńňòóôõöøōőřśšşťùúûüūůűýÿžźż';
const String _plain =
    'aaaaaaaaacccdeeeeeeeegiiiiilnnnoooooooorssstuuuuuuuyyzzz';

/// Lower case without accents: `Façade` → `facade`.
String foldAccents(String s) {
  final StringBuffer out = StringBuffer();
  for (final int unit in s.toLowerCase().codeUnits) {
    final int at = unit < 0x80 ? -1 : _accented.codeUnits.indexOf(unit);
    out.writeCharCode(at < 0 ? unit : _plain.codeUnitAt(at));
  }
  return out.toString();
}

/// The label that opens a row: `**Family Group:**`, or plain `Family Group:`
/// (one to three capitalised words, so a sentence with a colon stays).
final RegExp _rowLabels = RegExp(
  r'\*\*[^*\n]{1,40}:\s*\*\*|'
  r'^[ \t]*(?:[*+-][ \t]+)?[A-Z][A-Za-z]*(?: [A-Z][A-Za-z]*){0,2}:',
  multiLine: true,
);

final RegExp _levelLabels = RegExp(
  r'\b(?:elementary|simple|standard|advanced|lexomasticon)(?: definition)?\W{0,4}:',
  caseSensitive: false,
);
final RegExp _notWord = RegExp(r"[^\p{L}\p{N}'’]+", unicode: true);
final RegExp _apostrophes = RegExp("['’]");

/// [text] as plain words with single spaces: `Fill, to the *brim*!` →
/// `fill to the brim`.
String wordsOnly(String text) => foldAccents(
  text,
).replaceAll(_apostrophes, '').replaceAll(_notWord, ' ').trim();

/// The definitions, lexical family and synonyms of [entry], ready to search.
String meaningText(Entry entry) {
  final StringBuffer out = StringBuffer(entry.definition ?? '');
  void read(List<Section> sections, {required bool inside}) {
    for (final Section s in sections) {
      final String heading = normalizeHeading(s.heading);
      final bool wanted =
          inside ||
          definitionAliases.contains(heading) ||
          relatedAliases.contains(heading) ||
          heading == 'synonyms';
      if (wanted) {
        out
          ..write(' ')
          ..write(s.rawBody);
      }
      read(s.subsections, inside: wanted);
    }
  }

  read(entry.sections, inside: false);
  return ' ${wordsOnly(out.toString().replaceAll(_rowLabels, ' ').replaceAll(_levelLabels, ' '))} ';
}

/// Letters to add, drop, change or swap to turn [a] into [b]; [limit] + 1
/// when it takes more than [limit].
int lettersOff(String a, String b, int limit) {
  if ((a.length - b.length).abs() > limit) {
    return limit + 1;
  }
  List<int> before = <int>[];
  List<int> row = <int>[for (int j = 0; j <= b.length; j++) j];
  for (int i = 1; i <= a.length; i++) {
    final List<int> next = <int>[i];
    for (int j = 1; j <= b.length; j++) {
      final int change = a[i - 1] == b[j - 1] ? 0 : 1;
      int best = math.min(
        math.min(next[j - 1], row[j]) + 1,
        row[j - 1] + change,
      );
      if (i > 1 && j > 1 && a[i - 1] == b[j - 2] && a[i - 2] == b[j - 1]) {
        best = math.min(best, before[j - 2] + 1);
      }
      next.add(best);
    }
    if (next.reduce(math.min) > limit) {
      return limit + 1;
    }
    before = row;
    row = next;
  }
  return row.last;
}

/// Built with the index, off the main thread.
// shortcut: meanings are scanned on every keystroke, which is quick for
// thousands of words; add a word → entries map before about 20,000.
class WordSearch {
  /// [words]: each title once.
  factory WordSearch(Iterable<Entry> words) {
    final List<_Word> sorted = <_Word>[
      for (final Entry e in words)
        (key: wordsOnly(e.title), meaning: meaningText(e), entry: e),
    ]..sort((_Word a, _Word b) => a.key.compareTo(b.key));
    return WordSearch._(sorted);
  }

  const WordSearch._(this._words);

  final List<_Word> _words;

  /// How many letters of [query] count towards the 4-letter start.
  static int typedLength(String query) => wordsOnly(query).length;

  /// Up to [count] titles in a row: [before] ones, the closest (the first
  /// that starts with [query], else the next in the alphabet), then the rest.
  /// Near either end of the alphabet the row shifts so it stays full.
  ClosestWords closest(
    String query, {
    required int before,
    required int count,
  }) {
    if (_words.isEmpty || count <= 0) {
      return (words: const <Entry>[], closest: 0);
    }
    final String q = wordsOnly(query);
    int low = 0;
    int high = _words.length;
    while (low < high) {
      final int mid = (low + high) ~/ 2;
      if (_words[mid].key.compareTo(q) < 0) {
        low = mid + 1;
      } else {
        high = mid;
      }
    }
    final int at = math.min(low, _words.length - 1);
    final int first = math.max(0, at - math.min(before, count - 1));
    final int end = math.min(first + count, _words.length);
    final int start = math.max(0, end - count);
    return (
      words: <Entry>[for (int i = start; i < end; i++) _words[i].entry],
      closest: at - start,
    );
  }

  /// Entries whose [meaningText] has a word starting with [query]: whole-word
  /// matches first, then the rest, each A to Z, without [except].
  List<Entry> mentioning(
    String query, {
    required int limit,
    Iterable<Entry> except = const <Entry>[],
  }) {
    final String q = wordsOnly(query);
    if (q.isEmpty || limit <= 0) {
      return const <Entry>[];
    }
    final Set<String> skip = <String>{for (final Entry e in except) e.id};
    final List<Entry> whole = <Entry>[];
    final List<Entry> starts = <Entry>[];
    for (final _Word w in _words) {
      if (skip.contains(w.entry.id) || !w.meaning.contains(' $q')) {
        continue;
      }
      if (w.meaning.contains(' $q ')) {
        whole.add(w.entry);
        if (whole.length == limit) {
          break;
        }
      } else if (starts.length < limit) {
        starts.add(w.entry);
      }
    }
    return <Entry>[...whole, ...starts].take(limit).toList();
  }

  /// The title that is [query] but for accents and punctuation.
  Entry? sameLetters(String query) {
    final String q = wordsOnly(query);
    for (final _Word w in _words) {
      if (q.isNotEmpty && w.key == q) {
        return w.entry;
      }
    }
    return null;
  }

  /// Whether a single near miss is sure enough to open unasked: one letter
  /// off in a word of 6 or more, first letter right. Measured over 6,000
  /// English words, shorter words and 2-letter slips were too often real
  /// words of their own (`flier` / `fleer`, `concretion` / `conception`).
  static bool isSureSlip(String query, Entry entry) {
    final String q = wordsOnly(query);
    final String title = wordsOnly(entry.title);
    return q.length >= 6 &&
        title.startsWith(q[0]) &&
        lettersOff(q, title, 1) <= 1;
  }

  /// Titles 1 letter off [query] (1 or 2 from 6 letters up). None under
  /// 4 letters.
  List<Entry> nearMisses(String query) {
    final String q = wordsOnly(query);
    if (q.length < 4) {
      return const <Entry>[];
    }
    final int limit = q.length < 6 ? 1 : 2;
    return <Entry>[
      for (final _Word w in _words)
        if (lettersOff(q, w.key, limit) <= limit) w.entry,
    ];
  }
}

typedef _Word = ({String key, String meaning, Entry entry});
