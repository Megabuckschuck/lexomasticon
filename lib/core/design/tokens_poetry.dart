import 'package:flutter/widgets.dart';

import 'package:lexomasticon/core/design/json_readers.dart';

/// Poetry Corner strings (M7). Lives under `copy.poetry` in the overrides.
/// The defaults sit on the constructor so the group stays self-contained;
/// `design_defaults.dart` uses `PoetryCopy()`.
@immutable
class PoetryCopy {
  const PoetryCopy({
    this.buttonLabel = 'Poetry Corner',
    this.header =
        'Choose as much or as little as you like. Only your Theme and Style are required to begin.',
    this.seedLabel = 'Seed word',
    this.seedHint = 'Type any word, or pick one from the list',
    this.wordsCredit =
        'Everyday words: English Speller Database, © 2000-2026 Kevin Atkinson',
    this.seedNone = 'No seed word',
    this.seedLoading = 'Loading words…',
    this.sceneLabel = 'Describe the scene',
    this.themeLabel = 'Theme (required)',
    this.meaningLabel = 'Main meaning or feeling',
    this.styleLabel = 'Style',
    this.customStyleLabel = 'Custom style',
    this.toneLabel = 'Tone',
    this.remainingFormat = '[{count} characters remain]',
    this.styleRegular = 'Regular',
    this.styleThreeStanzas = '3-Stanzas',
    this.styleHaiku = 'Haiku',
    this.styleLimerick = 'Limerick',
    this.styleSonnet = 'Sonnet',
    this.tonePlayful = 'Playful',
    this.toneContrast = 'Contrast',
    this.toneSad = 'Sad',
    this.toneCalm = 'Calm',
    this.writeButton = 'Write poem',
    this.writing = 'Writing your poem…',
    this.unavailableDevice =
        "Poetry Corner needs Apple Intelligence, which isn't available on this iPad.",
    this.unavailableOff =
        'Turn on Apple Intelligence in Settings to use Poetry Corner.',
    this.unavailableNotReady =
        'Apple Intelligence is still getting ready on this iPad. Try again shortly.',
    this.checkAgain = 'Check again',
    this.writeFailed =
        "The poem couldn't be written. Try a different theme or wording.",
    this.styleFailed =
        "The poem couldn't be written in that style. Try again or change the wording.",
    this.shapeTitle = 'Verse shape',
    this.noteTitle = 'Theme and mood',
    this.linesFormat = 'Lines: {count} of {expected}',
    this.stanzasFormat = 'Stanzas: {sizes}',
    this.syllablesFormat = 'Syllables (estimate): {list}',
    this.rhymeFormat = 'Rhyme pattern (estimate): {pattern}',
    this.noteFailed = "The theme and mood note couldn't be written this time.",
    this.noteRetry = 'Try again',
  });

  factory PoetryCopy.fromJson(
    Map<String, Object?> json, {
    PoetryCopy fallback = const PoetryCopy(),
  }) {
    return PoetryCopy(
      buttonLabel: readString(json, 'buttonLabel', fallback.buttonLabel),
      header: readString(json, 'header', fallback.header),
      seedLabel: readString(json, 'seedLabel', fallback.seedLabel),
      seedHint: readString(json, 'seedHint', fallback.seedHint),
      wordsCredit: readString(json, 'wordsCredit', fallback.wordsCredit),
      seedNone: readString(json, 'seedNone', fallback.seedNone),
      seedLoading: readString(json, 'seedLoading', fallback.seedLoading),
      sceneLabel: readString(json, 'sceneLabel', fallback.sceneLabel),
      themeLabel: readString(json, 'themeLabel', fallback.themeLabel),
      meaningLabel: readString(json, 'meaningLabel', fallback.meaningLabel),
      styleLabel: readString(json, 'styleLabel', fallback.styleLabel),
      customStyleLabel: readString(
        json,
        'customStyleLabel',
        fallback.customStyleLabel,
      ),
      toneLabel: readString(json, 'toneLabel', fallback.toneLabel),
      remainingFormat: readString(
        json,
        'remainingFormat',
        fallback.remainingFormat,
      ),
      styleRegular: readString(json, 'styleRegular', fallback.styleRegular),
      styleThreeStanzas: readString(
        json,
        'styleThreeStanzas',
        fallback.styleThreeStanzas,
      ),
      styleHaiku: readString(json, 'styleHaiku', fallback.styleHaiku),
      styleLimerick: readString(json, 'styleLimerick', fallback.styleLimerick),
      styleSonnet: readString(json, 'styleSonnet', fallback.styleSonnet),
      tonePlayful: readString(json, 'tonePlayful', fallback.tonePlayful),
      toneContrast: readString(json, 'toneContrast', fallback.toneContrast),
      toneSad: readString(json, 'toneSad', fallback.toneSad),
      toneCalm: readString(json, 'toneCalm', fallback.toneCalm),
      writeButton: readString(json, 'writeButton', fallback.writeButton),
      writing: readString(json, 'writing', fallback.writing),
      unavailableDevice: readString(
        json,
        'unavailableDevice',
        fallback.unavailableDevice,
      ),
      unavailableOff: readString(
        json,
        'unavailableOff',
        fallback.unavailableOff,
      ),
      unavailableNotReady: readString(
        json,
        'unavailableNotReady',
        fallback.unavailableNotReady,
      ),
      checkAgain: readString(json, 'checkAgain', fallback.checkAgain),
      writeFailed: readString(json, 'writeFailed', fallback.writeFailed),
      styleFailed: readString(json, 'styleFailed', fallback.styleFailed),
      shapeTitle: readString(json, 'shapeTitle', fallback.shapeTitle),
      noteTitle: readString(json, 'noteTitle', fallback.noteTitle),
      linesFormat: readString(json, 'linesFormat', fallback.linesFormat),
      stanzasFormat: readString(json, 'stanzasFormat', fallback.stanzasFormat),
      syllablesFormat: readString(
        json,
        'syllablesFormat',
        fallback.syllablesFormat,
      ),
      rhymeFormat: readString(json, 'rhymeFormat', fallback.rhymeFormat),
      noteFailed: readString(json, 'noteFailed', fallback.noteFailed),
      noteRetry: readString(json, 'noteRetry', fallback.noteRetry),
    );
  }

  /// Home button and page name.
  final String buttonLabel;

  /// Italic line under the title (his file, verbatim).
  final String header;
  final String seedLabel;
  final String seedHint;

  /// The licence's required notice for the everyday seed words.
  final String wordsCredit;

  /// Picker entry that clears the seed.
  final String seedNone;

  /// Under the picker while the library is still loading.
  final String seedLoading;
  final String sceneLabel;
  final String themeLabel;
  final String meaningLabel;
  final String styleLabel;
  final String customStyleLabel;
  final String toneLabel;

  /// Counter under a limited field; {count} is replaced.
  final String remainingFormat;
  final String styleRegular;
  final String styleThreeStanzas;
  final String styleHaiku;
  final String styleLimerick;
  final String styleSonnet;
  final String tonePlayful;
  final String toneContrast;
  final String toneSad;
  final String toneCalm;
  final String writeButton;
  final String writing;
  final String unavailableDevice;
  final String unavailableOff;
  final String unavailableNotReady;
  final String checkAgain;
  final String writeFailed;
  final String styleFailed;
  final String shapeTitle;
  final String noteTitle;

  /// {count} and {expected} are replaced.
  final String linesFormat;

  /// {sizes} is replaced, e.g. 4 + 4.
  final String stanzasFormat;

  /// {list} is replaced, e.g. 5-7-5.
  final String syllablesFormat;

  /// {pattern} is replaced, e.g. AABBA.
  final String rhymeFormat;
  final String noteFailed;
  final String noteRetry;
}
