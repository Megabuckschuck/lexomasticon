import 'package:lexomasticon/features/poetry/domain/poem_request.dart';

/// Stanzas of a poem: blocks of non-empty lines split by blank lines.
List<List<String>> stanzasOf(String poem) {
  final List<List<String>> stanzas = <List<String>>[];
  List<String> current = <String>[];
  for (final String raw in poem.split('\n')) {
    final String line = raw.trim();
    if (line.isEmpty) {
      if (current.isNotEmpty) {
        stanzas.add(current);
        current = <String>[];
      }
    } else {
      current.add(line);
    }
  }
  if (current.isNotEmpty) {
    stanzas.add(current);
  }
  return stanzas;
}

/// Exact shape check: the poem's stanza sizes must equal the style's.
/// Returns null when the poem fits, else a short reason the model can act on.
final RegExp _letterOrDigit = RegExp(r'[\p{L}\p{N}]', unicode: true);

String? shapeProblem(String poem, PoemStyle style) {
  // Every counted line must hold a word: punctuation-only lines are not verse.
  if (stanzasOf(poem)
      .expand((List<String> s) => s)
      .any((String line) => !_letterOrDigit.hasMatch(line))) {
    return 'Every line must contain words.';
  }
  final List<int> sizes = stanzasOf(
    poem,
  ).map((List<String> s) => s.length).toList();
  final int lines = sizes.fold(0, (int a, int b) => a + b);
  if (lines != style.lineCount) {
    return 'You wrote $lines lines; it must have exactly ${style.lineCount}.';
  }
  if (style.stanzas.length > 1 && !_sameList(sizes, style.stanzas)) {
    return 'Write ${style.stanzas.length} stanzas of '
        '${style.stanzas.first} lines, separated by a blank line.';
  }
  return null;
}

/// Best-effort prosody check, run after [shapeProblem] passes. Syllables and
/// rhyme are spelling-based estimates, so only clear misses count; the
/// caller retries with the reason and accepts the poem after the retries.
String? prosodyProblem(String poem, PoemStyle style) {
  final List<String> lines = stanzasOf(
    poem,
  ).expand((List<String> s) => s).toList();
  switch (style) {
    case PoemStyle.haiku:
      const List<int> target = <int>[5, 7, 5];
      for (int i = 0; i < lines.length && i < target.length; i++) {
        if ((syllablesInLine(lines[i]) - target[i]).abs() >= 2) {
          return 'A haiku has 5, 7 and 5 syllables; line ${i + 1} has about '
              '${syllablesInLine(lines[i])}.';
        }
      }
    case PoemStyle.limerick:
      if (lines.length == 5) {
        final List<String> k = lines.map(rhymeKey).toList();
        // An empty key (no word at the end) never counts as a rhyme.
        final bool aabba =
            !k.contains('') &&
            k[0] == k[1] &&
            k[0] == k[4] &&
            k[2] == k[3] &&
            k[2] != k[0];
        if (!aabba) {
          return 'Lines 1, 2 and 5 of a limerick must rhyme, and lines 3 and 4 '
              'must rhyme with each other.';
        }
      }
    case PoemStyle.sonnet:
      for (int i = 0; i < lines.length; i++) {
        final int n = syllablesInLine(lines[i]);
        if (n < 7 || n > 13) {
          return 'Each sonnet line needs about 10 syllables (iambic '
              'pentameter); line ${i + 1} has about $n.';
        }
      }
    case PoemStyle.regular:
    case PoemStyle.threeStanzas:
      break;
  }
  return null;
}

bool _sameList(List<int> a, List<int> b) {
  if (a.length != b.length) {
    return false;
  }
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}

/// What the left box shows. Line and stanza counts are exact; syllables and
/// rhyme come from spelling, so the box words them as estimates.
class ShapeReport {
  const ShapeReport({
    required this.style,
    required this.lines,
    required this.stanzaSizes,
    required this.syllables,
    required this.rhyme,
  });

  final PoemStyle style;
  final int lines;
  final List<int> stanzaSizes;

  /// Estimated syllables per line.
  final List<int> syllables;

  /// Estimated rhyme letters per line, e.g. `AABBA`.
  final String rhyme;

  bool get linesMatch => lines == style.lineCount;
}

ShapeReport appraiseShape(String poem, PoemStyle style) {
  final List<List<String>> stanzas = stanzasOf(poem);
  final List<String> lines = stanzas.expand((List<String> s) => s).toList();
  return ShapeReport(
    style: style,
    lines: lines.length,
    stanzaSizes: stanzas.map((List<String> s) => s.length).toList(),
    syllables: lines.map(syllablesInLine).toList(),
    rhyme: rhymePattern(lines),
  );
}

final RegExp _word = RegExp(r"[A-Za-z']+");

int syllablesInLine(String line) => _word
    .allMatches(line)
    .map((Match m) => countSyllables(m.group(0)!))
    .fold(0, (int a, int b) => a + b);

// Common words the vowel-group rule miscounts.
const Map<String, int> _syllableExceptions = <String, int>{
  'the': 1,
  'fire': 1,
  'hour': 1,
  'our': 1,
  'every': 2,
  'evening': 2,
  'poem': 2,
  'quiet': 2,
  'being': 2,
  'people': 2,
  'little': 2,
  'beautiful': 3,
  'idea': 3,
  'area': 3,
  'science': 2,
  'business': 2,
  'heaven': 2,
  'given': 2,
  'naive': 2,
  'real': 1,
  'lion': 2,
  'create': 2,
};

final RegExp _vowelGroup = RegExp(r'[aeiouy]+');

/// Spelling-based syllable estimate.
int countSyllables(String word) {
  final String w = word.toLowerCase().replaceAll("'", '');
  if (w.isEmpty) {
    return 0;
  }
  final int? known = _syllableExceptions[w];
  if (known != null) {
    return known;
  }
  if (w.length <= 3) {
    return 1;
  }
  String s = w;
  // Silent endings: "-e", "-es", "-ed" (but keep "-le", "-ted", "-ded").
  if (s.endsWith('e') && !s.endsWith('le') && !s.endsWith('ee')) {
    s = s.substring(0, s.length - 1);
  } else if (s.endsWith('es') &&
      !RegExp(r'(ss|sh|ch|x|z|ce|ge|se)es$').hasMatch(s)) {
    s = s.substring(0, s.length - 2);
  } else if (s.endsWith('ed') && !RegExp(r'[td]ed$').hasMatch(s)) {
    s = s.substring(0, s.length - 2);
  }
  final int count = _vowelGroup.allMatches(s).length;
  return count < 1 ? 1 : count;
}

// Eye rhymes (look alike, don't rhyme) and sound rhymes (rhyme, look apart).
const Map<String, String> _rhymeSound = <String, String>{
  'love': 'uv',
  'dove': 'uv',
  'glove': 'uv',
  'above': 'uv',
  'of': 'uv',
  'move': 'oov',
  'prove': 'oov',
  'groove': 'oov',
  'moon': 'oon',
  'tune': 'oon',
  'june': 'oon',
  'soon': 'oon',
  'though': 'oh',
  'go': 'oh',
  'slow': 'oh',
  'snow': 'oh',
  'through': 'oo',
  'true': 'oo',
  'blue': 'oo',
  'you': 'oo',
  'new': 'oo',
  'night': 'ite',
  'light': 'ite',
  'white': 'ite',
  'bright': 'ite',
  'kite': 'ite',
  'height': 'ite',
};

final RegExp _rhymeTail = RegExp(r'[aeiouy]+[^aeiouy]*$');

/// The sound key two rhyming line endings share (spelling-based estimate).
String rhymeKey(String line) {
  final List<Match> words = _word.allMatches(line).toList();
  if (words.isEmpty) {
    return '';
  }
  final String last = words.last.group(0)!.toLowerCase().replaceAll("'", '');
  final String? known = _rhymeSound[last];
  if (known != null) {
    return known;
  }
  // Drop a silent final "e" so "time"/"rhyme" and "stone"/"alone" match.
  final String w = last.length > 2 && last.endsWith('e') && !last.endsWith('ee')
      ? last.substring(0, last.length - 1)
      : last;
  final Match? tail = _rhymeTail.firstMatch(w);
  // "y" as a vowel sounds like "i": "rhyme" matches "time".
  return (tail?.group(0) ?? w).replaceAll('y', 'i');
}

/// Letters per line: lines whose [rhymeKey] match share a letter.
String rhymePattern(List<String> lines) {
  final Map<String, String> letters = <String, String>{};
  final StringBuffer out = StringBuffer();
  for (final String line in lines) {
    final String key = rhymeKey(line);
    final String letter = letters.putIfAbsent(
      key,
      () => String.fromCharCode('A'.codeUnitAt(0) + letters.length % 26),
    );
    out.write(letter);
  }
  return out.toString();
}
