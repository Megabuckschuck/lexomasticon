import 'package:lexomasticon/core/design/tokens_poetry.dart';
import 'package:lexomasticon/core/markdown/section_reading.dart';
import 'package:lexomasticon/features/corpus/domain/corpus_index.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/poetry/domain/poem_request.dart';
import 'package:lexomasticon/features/poetry/domain/verse_shape.dart';
import 'package:lexomasticon/features/poetry/poem_writer.dart';
import 'package:lexomasticon/features/poetry/poetry_cubit.dart';

/// Turns Poetry Corner state into the words on screen. Kept out of
/// `presentation/` because it fills in the copy's `{tokens}`.
extension PoetryLabels on PoetryCopy {
  String styleName(PoemStyle style) => switch (style) {
    PoemStyle.regular => styleRegular,
    PoemStyle.threeStanzas => styleThreeStanzas,
    PoemStyle.haiku => styleHaiku,
    PoemStyle.limerick => styleLimerick,
    PoemStyle.sonnet => styleSonnet,
  };

  String toneName(PoemTone tone) => switch (tone) {
    PoemTone.playful => tonePlayful,
    PoemTone.contrast => toneContrast,
    PoemTone.sad => toneSad,
    PoemTone.calm => toneCalm,
  };

  String remaining(int count) =>
      remainingFormat.replaceAll('{count}', '$count');

  /// The note shown instead of Write, or null when the model can run.
  String? unavailable(PoemAvailability? a) => switch (a) {
    null || PoemAvailability.available => null,
    PoemAvailability.appleIntelligenceNotEnabled => unavailableOff,
    PoemAvailability.modelNotReady => unavailableNotReady,
    PoemAvailability.deviceNotEligible ||
    PoemAvailability.unsupported => unavailableDevice,
  };

  String failure(PoetryError error) => switch (error) {
    PoetryError.writeFailed => writeFailed,
    PoetryError.styleFailed => styleFailed,
  };

  /// The left box, one line each.
  List<String> shapeLines(ShapeReport r) => <String>[
    linesFormat
        .replaceAll('{count}', '${r.lines}')
        .replaceAll('{expected}', '${r.style.lineCount}'),
    if (r.style.stanzas.length > 1 || r.stanzaSizes.length > 1)
      stanzasFormat.replaceAll('{sizes}', r.stanzaSizes.join(' + ')),
    syllablesFormat.replaceAll('{list}', r.syllables.join('-')),
    if (r.style == PoemStyle.limerick || r.style == PoemStyle.sonnet)
      rhymeFormat.replaceAll('{pattern}', r.rhyme),
  ];
}

/// The `(7) ` rank in front of a continuum stop.
final RegExp _rank = RegExp(r'^\(\d{1,2}\)\s*');

/// The seed a library entry gives the poem: its word, short definition and
/// related words (bounded later by [PoemSeed.bounded]).
PoemSeed seedFromEntry(Entry entry) => PoemSeed(
  word: entry.displayTitle,
  definition: entry.definition ?? '',
  // The continuum's core concepts first, then the Lexical Family.
  related: <String>[
    for (final Section s in entry.sections)
      if (roleOf(s) == SectionRole.continuumTrail)
        for (final ContinuumStop stop in continuumLine(s, entry))
          if (!stop.seed) stop.label.replaceFirst(_rank, '').trim(),
    ...entry.related.map((LinkRef r) => r.label),
  ],
);

/// What the seed field holds when nothing is picked from the list: a
/// library word brings its related words, any other word stands on its own
/// (his "open slather", 8 Dec); blank means no seed.
PoemSeed? seedFromTyped(String text, CorpusIndex? index) {
  final String word = text.trim();
  if (word.isEmpty) {
    return null;
  }
  final Entry? entry = index?.lookup(word);
  return entry == null ? PoemSeed(word: word) : seedFromEntry(entry);
}
