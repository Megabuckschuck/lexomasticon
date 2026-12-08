import 'package:lexomasticon/features/poetry/domain/poem_request.dart';

final RegExp _markdownMarks = RegExp(r'[*_`]+');
final RegExp _heading = RegExp(r'^\s*#{1,6}\s+');
final RegExp _listMarker = RegExp(r'^\s*(?:[-•]\s+|\d+[.)]\s+)');
final RegExp _titlePrefix = RegExp(r'^\s*title\s*:', caseSensitive: false);
final RegExp _quotes = RegExp(r'^["“”]+|["“”]+$');

/// Cleans a model reply into plain verse. A first line is dropped as a
/// title only on structural evidence (a `Title:` line, a markdown heading,
/// or a one-line first block before the real stanzas), never just because
/// it contains the theme.
String normalizePoem(String raw, PoemStyle style) {
  final List<String> lines = raw.replaceAll('\r\n', '\n').split('\n');
  if (lines.isNotEmpty &&
      (_titlePrefix.hasMatch(lines.first) || _heading.hasMatch(lines.first))) {
    lines.removeAt(0);
  }
  final List<String> cleaned = lines
      .map(
        (String l) => l
            .replaceFirst(_heading, '')
            .replaceFirst(_listMarker, '')
            .replaceAll(_markdownMarks, '')
            .trim()
            .replaceAll(_quotes, '')
            .trim(),
      )
      .toList();
  final List<List<String>> blocks = _blocks(cleaned);
  // Regular and 3-Stanzas are built of 4-line stanzas, so a one-line first
  // block there is a title. Haiku, Limerick and Sonnet may be laid out
  // freely, so only a `Title:` line or a heading counts for them.
  if (style.stanzas.length > 1 &&
      blocks.length > 1 &&
      blocks.first.length == 1) {
    blocks.removeAt(0);
  }
  return blocks.map((List<String> b) => b.join('\n')).join('\n\n');
}

List<List<String>> _blocks(List<String> lines) {
  final List<List<String>> blocks = <List<String>>[];
  List<String> current = <String>[];
  for (final String line in lines) {
    if (line.isEmpty) {
      if (current.isNotEmpty) {
        blocks.add(current);
        current = <String>[];
      }
    } else {
      current.add(line);
    }
  }
  if (current.isNotEmpty) {
    blocks.add(current);
  }
  return blocks;
}

final RegExp _sentenceEnd = RegExp(r'(?<=[.!?])\s+');

/// Sentences of the theme-and-mood note, cleaned of markdown.
List<String> noteSentences(String raw) => raw
    .replaceAll(_markdownMarks, '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim()
    .split(_sentenceEnd)
    .where((String s) => s.trim().isNotEmpty)
    .toList();

/// The note as shown: at most three sentences, or null when it has fewer
/// than two (the caller retries once, then shows the note error).
String? normalizeNote(String raw) {
  final List<String> sentences = noteSentences(raw);
  if (sentences.length < 2) {
    return null;
  }
  return sentences.take(3).join(' ');
}

/// Character ranges in [poem] to show in crimson: whole-word, case-
/// insensitive matches of [keywords], with simple endings (s, es, ed, ing).
List<(int, int)> seedWordRanges(String poem, List<String> keywords) {
  final List<String> words = keywords
      .map((String k) => k.trim())
      .where((String k) => k.isNotEmpty)
      .toList();
  if (words.isEmpty) {
    return const <(int, int)>[];
  }
  // Longest first, so "black hole" wins over "black".
  words.sort((String a, String b) => b.length.compareTo(a.length));
  final String alternatives = words.map(RegExp.escape).join('|');
  final RegExp pattern = RegExp(
    // A possessive ("moonlight's", straight or curly) counts as the word.
    "(?<![A-Za-z'’])(?:$alternatives)(?:['’]s|s|es|ed|ing)?(?![A-Za-z'’])",
    caseSensitive: false,
  );
  return pattern.allMatches(poem).map((Match m) => (m.start, m.end)).toList();
}
