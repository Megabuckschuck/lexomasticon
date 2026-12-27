// The colour maths of docs/colour-matrix-&-dynamic-swatch-narrowing.md (M8).
// Pure Dart.

import 'dart:math' as math;

import 'package:lexomasticon/features/colour/domain/colour_names.dart';
import 'package:lexomasticon/features/corpus/domain/word_search.dart';

/// Swatches in every row, and rows from the first to the finest.
const int kSwatchesPerRow = 12;
const int kSwatchLevels = 5;

/// An opaque colour, 0–255 per channel.
class Rgb {
  const Rgb(this.r, this.g, this.b);

  const Rgb.value(int v)
    : r = (v >> 16) & 0xff,
      g = (v >> 8) & 0xff,
      b = v & 0xff;

  static const Rgb white = Rgb(255, 255, 255);
  static const Rgb black = Rgb(0, 0, 0);

  final int r;
  final int g;
  final int b;

  int get argb => 0xff000000 | r << 16 | g << 8 | b;

  /// `#14b8a6`
  String get hex =>
      '#${<int>[r, g, b].map((int c) => c.toRadixString(16).padLeft(2, '0')).join()}';

  /// `rgb(20, 184, 166)`
  String get code => 'rgb($r, $g, $b)';

  /// [t] of the way to [other].
  Rgb towards(Rgb other, double t) => Rgb(
    (r + (other.r - r) * t).round(),
    (g + (other.g - g) * t).round(),
    (b + (other.b - b) * t).round(),
  );

  /// "reverse colour": 255 minus each channel.
  Rgb get reverse => Rgb(255 - r, 255 - g, 255 - b);

  /// The two "cohesive hues", fitted to his worked example (#14b8a6 →
  /// #062824 and #e6faf7).
  Rgb get darkHue => towards(black, 0.78);
  Rgb get lightHue => towards(white, 0.9);

  @override
  bool operator ==(Object other) =>
      other is Rgb && other.r == r && other.g == g && other.b == b;

  @override
  int get hashCode => Object.hash(r, g, b);

  @override
  String toString() => hex;
}

/// What was typed: a colour, and whether it is a broad family ("blue").
typedef ColourSeed = ({Rgb colour, bool family});

final RegExp _hex = RegExp(r'^#?([0-9a-f]{3}|[0-9a-f]{6})$');
final RegExp _rgb = RegExp(
  r'^(?:rgb)?\s*\(?\s*(\d{1,3})\s*[, ]\s*(\d{1,3})\s*[, ]\s*(\d{1,3})\s*\)?$',
);

final int _longestName = <String>[
  ...kColourFamilies.keys,
  ...kNamedColours.keys,
].map((String n) => n.length).reduce(math.max);

/// A colour name, hexcode or RGB code; null when it is none of them. An
/// unlisted nuance falls back to its last words: `dusty blue` → `blue`.
ColourSeed? parseColour(String typed) {
  final String text = typed.trim().toLowerCase();
  // Before names: no colour name is made of hex digits alone.
  final String? hex = _hex.firstMatch(text)?.group(1);
  if (hex != null) {
    final String six = hex.length == 6
        ? hex
        : hex.split('').map((String c) => '$c$c').join();
    return (colour: Rgb.value(int.parse(six, radix: 16)), family: false);
  }
  final RegExpMatch? rgb = _rgb.firstMatch(text);
  if (rgb != null) {
    final List<int> c = <int>[
      for (int i = 1; i <= 3; i++) int.parse(rgb.group(i)!),
    ];
    return c.any((int v) => v > 255)
        ? null
        : (colour: Rgb(c[0], c[1], c[2]), family: false);
  }
  final List<String> words = wordsOnly(text).split(' ');
  // From the last word back, so the longest known name wins; a pasted
  // paragraph stops once it is longer than any name.
  ColourSeed? seed;
  String name = '';
  for (final String word in words.reversed) {
    name = '$word$name'.replaceAll('gray', 'grey');
    if (name.length > _longestName) {
      break;
    }
    final int? family = kColourFamilies[name];
    final int? value = family ?? kNamedColours[name];
    if (value != null) {
      seed = (colour: Rgb.value(value), family: family != null);
    }
  }
  return seed;
}

/// One row, lightest to darkest, always [kSwatchesPerRow] different colours.
class SwatchRow {
  const SwatchRow._(this.swatches, this._ladder);

  /// Level 1. A family runs from its lightest to its darkest; any other
  /// colour stands in the row itself, 5 lighter before it and 6 darker after.
  factory SwatchRow.first(ColourSeed seed) {
    final Rgb c = seed.colour;
    if (seed.family) {
      final List<Rgb> row = <Rgb>[
        for (int i = 0; i < kSwatchesPerRow; i++) _shade(c, (i + 1) / 13),
      ];
      return SwatchRow._(row, <Rgb>[Rgb.white, ...row, Rgb.black]);
    }
    final (List<Rgb> lighter, List<Rgb> darker) = _around(
      c,
      Rgb.white,
      Rgb.black,
      lighter: 5,
      darker: 6,
    );
    final List<Rgb> row = <Rgb>[...lighter, c, ...darker];
    return SwatchRow._(row, <Rgb>[Rgb.white, ...row, Rgb.black]);
  }

  /// The "narrow colour" row under swatch [index]: 6 lighter and 6 darker,
  /// kept between its two neighbours.
  SwatchRow narrow(int index) {
    final Rgb seed = swatches[index];
    // From 1: the first swatch can equal the outer fence (white).
    final int at = _ladder.indexOf(seed, 1);
    final (List<Rgb> lighter, List<Rgb> darker) = _around(
      seed,
      _ladder[at - 1],
      _ladder[at + 1],
      lighter: 6,
      darker: 6,
    );
    return SwatchRow._(
      <Rgb>[...lighter, ...darker],
      <Rgb>[_ladder[at - 1], ...lighter, seed, ...darker, _ladder[at + 1]],
    );
  }

  final List<Rgb> swatches;

  /// The row with the colour it was made from and its two outer fences.
  final List<Rgb> _ladder;

  /// 0 = white, 0.5 = [c], 1 = black.
  static Rgb _shade(Rgb c, double t) =>
      t < 0.5 ? Rgb.white.towards(c, t * 2) : c.towards(Rgb.black, t * 2 - 1);

  /// White has nothing lighter and black nothing darker: the other side then
  /// makes up the number.
  static (List<Rgb>, List<Rgb>) _around(
    Rgb seed,
    Rgb light,
    Rgb dark, {
    required int lighter,
    required int darker,
  }) {
    // A side short of room gives its share to the other while the two can
    // still hold the whole row between them.
    final int above = _room(seed, light, 1);
    final int below = _room(seed, dark, -1);
    if (above + below >= lighter + darker) {
      final int up = math.max(
        math.min(lighter, above),
        lighter + darker - below,
      );
      return (
        _steps(seed, light, up, 1).reversed.toList(),
        _steps(seed, dark, lighter + darker - up, -1),
      );
    }
    List<Rgb> up = _steps(seed, light, lighter, 1);
    List<Rgb> down = _steps(seed, dark, darker, -1);
    final int all = lighter + darker;
    if (up.length < lighter) {
      down = _steps(seed, dark, all - up.length, -1);
    } else if (down.length < darker) {
      up = _steps(seed, light, all - down.length, 1);
    }
    return (up.reversed.toList(), down);
  }

  /// How many single steps lie between [seed] and [fence], both left out.
  static int _room(Rgb seed, Rgb fence, int direction) {
    final List<int> gaps = <int>[
      (fence.r - seed.r) * direction,
      (fence.g - seed.g) * direction,
      (fence.b - seed.b) * direction,
    ];
    return gaps.any((int g) => g < 0)
        ? 0
        : math.max(0, gaps[0] + gaps[1] + gaps[2] - 1);
  }

  /// [count] different colours from [seed] (left out) towards [fence] (left
  /// out). Close neighbours have few whole RGB values between them: then one
  /// channel moves by one at a time, spread over the gap. Only when the gap
  /// holds fewer than [count] colours does the row run on past the fence, by
  /// the units it is short.
  static List<Rgb> _steps(Rgb seed, Rgb fence, int count, int direction) {
    final List<int> c = <int>[seed.r, seed.g, seed.b];
    final List<int> to = <int>[fence.r, fence.g, fence.b];
    int left(int channel) => (to[channel] - c[channel]) * direction;
    if (<int>[0, 1, 2].every((int ch) => left(ch) >= 0)) {
      final List<Rgb> even = <Rgb>[
        for (int i = 1; i <= count; i++) seed.towards(fence, i / (count + 1)),
      ];
      if (<Rgb>{seed, ...even, fence}.length == count + 2) {
        return even;
      }
    }
    final List<Rgb> path = <Rgb>[];
    void move(int channel) {
      c[channel] += direction;
      path.add(Rgb(c[0], c[1], c[2]));
    }

    // Inside: the channel with the furthest to go moves first.
    while (left(0) > 0 || left(1) > 0 || left(2) > 0) {
      int next = 1;
      for (final int ch in <int>[2, 0]) {
        if (left(ch) > left(next)) {
          next = ch;
        }
      }
      move(next);
    }
    if (path.length > count) {
      return <Rgb>[
        for (int i = 1; i <= count; i++)
          path[(i * path.length / (count + 1)).round() - 1],
      ];
    }
    // Past it, until white or black.
    final int end = direction > 0 ? 255 : 0;
    for (int ch = 1; path.length < count && c.any((int v) => v != end); ch++) {
      if (c[ch % 3] != end) {
        move(ch % 3);
      }
    }
    return path;
  }
}
