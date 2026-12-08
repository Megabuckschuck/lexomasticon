// Builds assets/words/everyday.txt, the everyday English words Poetry
// Corner suggests as seeds, from the English Speller Database
// (github.com/en-wl/wordlist, branch v2, data/scowl-pre.txt).
//
//   dart run tool/everyday_words.dart <path to scowl-pre.txt>
//
// The source file stays outside the repo; only the word list is committed.
import 'dart:io';

const String everydayWordsAsset = 'assets/words/everyday.txt';

/// ESDB size 50 = "medium": common words found in most dictionaries.
const int everydaySize = 50;

final RegExp _variantInfo = RegExp(
  r'^(?:[ABZCD_][.=?v~V\-@x]?(?: \{\d+\})?(?: |$))+$|^\+$',
);
final RegExp _plainWord = RegExp(r"^[a-z]+(?:[-'][a-z]+)*$");
final RegExp _firstSize = RegExp(r'^(\d+)');
const Set<String> _otherRegions = <String>{'US', 'CA'};

/// ESDB marks the worst words with usage notes like `(offensive-1)` and
/// `(vulgar-1)`; none of those are suggested.
final RegExp _offensiveNote = RegExp(r'\((?:offensive|vulgar|derogatory)');

/// Slurs ESDB leaves unmarked; reviewed by hand, extend as needed.
const Set<String> excludedWords = <String>{
  'fag',
  'faggot',
  'nigga',
  'dyke',
  'retard',
  'retarded',
  'spastic',
  'spaz',
  'tranny',
  'wog',
  'poof',
  'poofter',
  'slut',
  'whore',
  'gook',
  'coon',
  'chink',
  'kike',
  'paki',
  'wetback',
  'darkie',
  'abo',
  'boong',
};

/// Lower-case headwords of size [maxSize] or below, Australian spelling,
/// sorted and unique. Skips names, abbreviations, other regions' words,
/// rare/archaic marks, misspellings and non-preferred variants.
List<String> everydayWords(String text, {int maxSize = everydaySize}) {
  final Set<String> words = <String>{};
  for (final String group in text.split(RegExp(r'\n\s*\n'))) {
    final List<_Line> lines = <_Line>[
      for (final String raw in group.split('\n'))
        if (raw.trim().isNotEmpty && !raw.startsWith('#')) ?_Line.parse(raw),
    ];
    final bool groupHasD = lines.any((l) => l.spellings.containsKey('D'));
    for (final _Line l in lines) {
      if (l.size > maxSize ||
          l.otherRegion ||
          l.offensive ||
          !_australian(l, groupHasD)) {
        continue;
      }
      final String? w = _headword(l.lemma);
      if (w != null && !excludedWords.contains(w)) {
        words.add(w);
      }
    }
  }
  return words.toList()..sort();
}

/// D (Australian) as a preferred spelling, or B when the group has no D.
bool _australian(_Line l, bool groupHasD) {
  if (l.spellings.isEmpty) {
    return true;
  }
  final String? level = l.spellings[groupHasD ? 'D' : 'B'];
  return level == '' || level == '.';
}

String? _headword(String lemma) {
  // Annotations: - uncommon, @ archaic, ! infrequent, ~ inapplicable.
  if (lemma.isEmpty || '-@!~'.contains(lemma[0])) {
    return null;
  }
  final String w = lemma.replaceFirst(RegExp(r'\*$'), '');
  return _plainWord.hasMatch(w) ? w : null;
}

class _Line {
  const _Line(
    this.size,
    this.otherRegion,
    this.spellings,
    this.lemma,
    this.offensive,
  );

  final int size;
  final bool otherRegion;
  final Map<String, String> spellings;
  final String lemma;
  final bool offensive;

  static _Line? parse(String raw) {
    final List<String> parts = raw.split('#').first.split(': ');
    final Match? size = _firstSize.firstMatch(parts.first);
    if (size == null || parts.length < 2) {
      return null;
    }
    final bool otherRegion = parts.first.split(' ').any(_otherRegions.contains);
    final Map<String, String> spellings = <String, String>{};
    int lemmaAt = 1;
    if (parts.length > 2 && _variantInfo.hasMatch(parts[1])) {
      lemmaAt = 2;
      for (final String token in parts[1].split(' ')) {
        if (token.isNotEmpty && !token.startsWith('{') && token != '+') {
          spellings[token[0]] = token.substring(1);
        }
      }
    }
    // The lemma runs up to its <pos>, {note} or (usage); it may hold spaces.
    final String lemma = parts[lemmaAt].split(RegExp(r' [<{(]')).first.trim();
    return _Line(
      int.parse(size.group(1)!),
      otherRegion,
      spellings,
      lemma,
      _offensiveNote.hasMatch(parts[lemmaAt]),
    );
  }
}

void main(List<String> args) {
  if (args.length != 1) {
    stderr.writeln('usage: dart run tool/everyday_words.dart <scowl-pre.txt>');
    exitCode = 64;
    return;
  }
  final List<String> words = everydayWords(
    File(args.single).readAsStringSync(),
  );
  File(everydayWordsAsset)
    ..createSync(recursive: true)
    ..writeAsStringSync('${words.join('\n')}\n');
  stdout.writeln('Everyday words: ${words.length} → $everydayWordsAsset');
}
