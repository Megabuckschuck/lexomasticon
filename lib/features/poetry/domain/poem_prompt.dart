import 'package:lexomasticon/features/poetry/domain/poem_request.dart';

/// One request to the on-device model: standing instructions plus the ask.
class PoemPrompt {
  const PoemPrompt({required this.instructions, required this.prompt});

  final String instructions;
  final String prompt;
}

const int customStyleBudget = 100;

const String _poetInstructions =
    'You are a careful poet. Reply with the poem only: plain text, no title, '
    'no markdown, no quotation marks, no notes before or after. Separate '
    'stanzas with one blank line. Use British spelling.';

String _styleRule(PoemStyle style) => switch (style) {
  PoemStyle.regular =>
    'Write exactly 2 stanzas of 4 lines each (8 lines in total).',
  PoemStyle.threeStanzas =>
    'Write exactly 3 stanzas of 4 lines each (12 lines in total).',
  PoemStyle.haiku =>
    'Write a haiku: exactly 3 lines with 5, 7 and 5 syllables.',
  PoemStyle.limerick =>
    'Write a limerick: exactly 5 lines rhyming AABBA, lines 3 and 4 shorter.',
  PoemStyle.sonnet => 'Write a sonnet: exactly 14 lines in iambic pentameter.',
};

String _toneWord(PoemTone tone) => switch (tone) {
  PoemTone.playful => 'playful',
  PoemTone.contrast => 'built on contrast',
  PoemTone.sad => 'sad',
  PoemTone.calm => 'calm',
};

String _clip(String text, int max) =>
    text.length <= max ? text : text.substring(0, max);

/// The poem request. Empty optional fields are left out; the custom style
/// is flavour and never changes the base style's line counts. [minimal]
/// keeps only theme, style and seed word (the retry after "too long").
PoemPrompt buildPoemPrompt(PoemRequest request, {bool minimal = false}) {
  final StringBuffer p = StringBuffer()
    ..writeln(_styleRule(request.style))
    ..writeln('Theme: ${request.theme.trim()}');
  final PoemSeed? seed = request.seed?.bounded();
  if (seed != null) {
    p.writeln('Seed word (use it in the poem): ${seed.word}');
  }
  if (!minimal) {
    if (seed != null && seed.definition.trim().isNotEmpty) {
      p.writeln(
        'Meaning of the seed word: '
        '${seed.definition}',
      );
    }
    if (seed != null && seed.related.isNotEmpty) {
      p.writeln(
        'Related words you may use: '
        '${seed.related.join(', ')}',
      );
    }
    if (request.scene.trim().isNotEmpty) {
      p.writeln('Scene: ${request.scene.trim()}');
    }
    if (request.meaning.trim().isNotEmpty) {
      p.writeln('Main meaning or feeling: ${request.meaning.trim()}');
    }
    if (request.tones.isNotEmpty) {
      p.writeln('Tone: ${request.tones.map(_toneWord).join(', ')}');
    }
    final String custom = request.effectiveCustomStyle;
    if (custom.isNotEmpty) {
      p.writeln(
        'Flavour it in the manner of: ${_clip(custom, customStyleBudget)} '
        '(keep the line counts above).',
      );
    }
  }
  return PoemPrompt(
    instructions: _poetInstructions,
    prompt: p.toString().trim(),
  );
}

/// The same request with the reason the last attempt failed the shape check.
/// [minimal] carries on the "too long" fallback, so a repair never brings
/// the dropped optional text back.
PoemPrompt buildRepairPrompt(
  PoemRequest request,
  String problem, {
  bool minimal = false,
}) {
  final PoemPrompt base = buildPoemPrompt(request, minimal: minimal);
  return PoemPrompt(
    instructions: base.instructions,
    prompt:
        '${base.prompt}\n\nYour last attempt was wrong: $problem '
        'Write the poem again, following the line counts exactly.',
  );
}

const String _criticInstructions =
    'You are a kind, precise poetry reader. Reply in plain text with 2 or 3 '
    'sentences, no markdown, no lists. Use British spelling.';

/// The right box: how well the poem carries the theme, tones and seed word.
PoemPrompt buildNotePrompt(PoemRequest request, String poem) {
  final StringBuffer p = StringBuffer()
    ..writeln(
      'In 2 or 3 sentences, say how well this poem carries its theme'
      '${request.tones.isEmpty ? '' : ', its tone'}'
      '${request.seed == null ? '' : ' and its seed word'}.',
    )
    ..writeln('Theme: ${request.theme.trim()}');
  if (request.tones.isNotEmpty) {
    p.writeln('Tone: ${request.tones.map(_toneWord).join(', ')}');
  }
  final PoemSeed? seed = request.seed?.bounded();
  if (seed != null) {
    p.writeln('Seed word: ${seed.word}');
  }
  p
    ..writeln()
    ..writeln(poem);
  return PoemPrompt(
    instructions: _criticInstructions,
    prompt: p.toString().trim(),
  );
}
