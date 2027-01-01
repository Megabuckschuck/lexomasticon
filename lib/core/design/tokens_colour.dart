import 'package:flutter/widgets.dart';

import 'package:lexomasticon/core/design/json_readers.dart';

/// Colour Search strings (M8). Lives under `copy.colour` in the overrides;
/// the defaults sit on the constructor, like `PoetryCopy`.
@immutable
class ColourCopy {
  const ColourCopy({
    this.buttonLabel = 'Colour Search',
    this.title = 'Colour codes (Hexcode and RGB) matches',
    this.hint = 'Type a colour, a hexcode or an RGB code',
    this.narrow = 'narrow colour',
    this.unknown =
        'No colour by that name. Try a simpler name such as teal, or a code such as #14b8a6.',
    this.reverse = 'reverse colour',
    this.selection = 'colour selection',
    this.dark = 'dark cohesive hue',
    this.light = 'light cohesive hue',
    this.glossy = 'glossy version',
    this.sample = 'Lexomasticon',
    this.reuse = 'Search from this colour',
    this.copyCode = 'Copy code',
    this.copied = 'Copied {code}',
    this.credit =
        'Colour names adapted from "Name that Color" by Chirag Mehta (chir.ag/projects/ntc), CC BY 2.5 (creativecommons.org/licenses/by/2.5).',
  });

  factory ColourCopy.fromJson(
    Map<String, Object?> json, {
    ColourCopy fallback = const ColourCopy(),
  }) {
    return ColourCopy(
      buttonLabel: readString(json, 'buttonLabel', fallback.buttonLabel),
      title: readString(json, 'title', fallback.title),
      hint: readString(json, 'hint', fallback.hint),
      narrow: readString(json, 'narrow', fallback.narrow),
      unknown: readString(json, 'unknown', fallback.unknown),
      reverse: readString(json, 'reverse', fallback.reverse),
      selection: readString(json, 'selection', fallback.selection),
      dark: readString(json, 'dark', fallback.dark),
      light: readString(json, 'light', fallback.light),
      glossy: readString(json, 'glossy', fallback.glossy),
      sample: readString(json, 'sample', fallback.sample),
      reuse: readString(json, 'reuse', fallback.reuse),
      copyCode: readString(json, 'copyCode', fallback.copyCode),
      copied: readString(json, 'copied', fallback.copied),
      credit: readString(json, 'credit', fallback.credit),
    );
  }

  /// Home button and page name.
  final String buttonLabel;

  /// Above the first bubble (his file, verbatim).
  final String title;

  /// In the empty bubble.
  final String hint;

  /// Above every narrowing row (his file, verbatim).
  final String narrow;

  /// After a name that isn't known.
  final String unknown;

  /// The five result swatches (his file, verbatim).
  final String reverse;
  final String selection;
  final String dark;
  final String light;
  final String glossy;

  /// Sample text on each of them, to judge it as a font colour.
  final String sample;

  /// Puts the chosen colour back in the first bubble.
  final String reuse;
  final String copyCode;

  /// `{code}` is the hexcode.
  final String copied;

  /// Under the results: the licence of the names needs it.
  final String credit;

  String copiedLine(String code) => copied.replaceAll('{code}', code);
}
