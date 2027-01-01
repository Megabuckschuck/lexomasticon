// The colour maths of docs/colour-matrix-&-dynamic-swatch-narrowing.md (M8).
// Pure Dart.

import 'dart:math' as math;

import 'package:lexomasticon/features/colour/domain/colour_names.dart';
import 'package:lexomasticon/features/colour/domain/ntc_colour_names.dart';
import 'package:lexomasticon/features/corpus/domain/word_search.dart';

/// Swatches in every row, and rows from the first to the finest.
const int kSwatchesPerRow = 12;
const int kSwatchLevels = 4;

/// The two finest rows (client, 30 Dec): 4 swatches, each this far from the
/// next ([Rgb.distance]), so the eye can tell them apart. They pass the chosen swatch's
/// neighbours on purpose: between those, 4 shades look the same.
const int kFineSwatches = 4;
const Map<int, double> kFineGaps = <int, double>{3: 9, 4: 6};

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

  /// How different two colours look: channels weighted as the eye does,
  /// 255 from black to white.
  double distance(Rgb other) => math.sqrt(
    0.30 * math.pow(r - other.r, 2) +
        0.59 * math.pow(g - other.g, 2) +
        0.11 * math.pow(b - other.b, 2),
  );

  /// "reverse colour": opposite on the colour wheel and in lightness, as in
  /// his worked example (#14b8a6 → #eb4759), but never near white or black.
  Rgb get reverse {
    final double l = _lightness;
    return _isGrey
        ? _opposite(l < 0.5 ? 0.85 : 0.15)
        : _opposite((1 - l).clamp(0.3, 0.7));
  }

  /// The two "cohesive hues": the same opposite hue, deep and pale.
  Rgb get darkHue => _opposite(0.15);
  Rgb get lightHue => _opposite(0.85);

  /// The text colour for [block], one of this colour's results: whichever of
  /// this colour, its deep and pale opposites and its own deep and pale
  /// shades reads best there.
  Rgb inkOn(Rgb block) => <Rgb>[
    this,
    darkHue,
    lightHue,
    reverse.darkHue,
    reverse.lightHue,
  ].reduce((Rgb a, Rgb b) => block.contrast(b) > block.contrast(a) ? b : a);

  /// The WCAG contrast ratio, 1 to 21.
  double contrast(Rgb other) {
    final double a = _luminance + 0.05;
    final double b = other._luminance + 0.05;
    return a > b ? a / b : b / a;
  }

  static double _linear(int c) {
    final double v = c / 255;
    return v <= 0.04045
        ? v / 12.92
        : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  }

  double get _luminance =>
      0.2126 * _linear(r) + 0.7152 * _linear(g) + 0.0722 * _linear(b);

  /// The closest colour name, as in "Bright Sun". Hue counts double, so a dark olive is never
  /// called by a brown's name just because both are dark.
  String get name {
    final _Lab at = _lab;
    double off((String, _Lab) n) {
      final _Lab to = n.$2;
      return math.pow(to.l - at.l, 2) +
          4 * (math.pow(to.a - at.a, 2) + math.pow(to.b - at.b, 2)).toDouble();
    }

    return _namePlaces
        .reduce(((String, _Lab) a, (String, _Lab) b) => off(b) < off(a) ? b : a)
        .$1
        .replaceAllMapped(_wordStart, (Match m) => m[0]!.toUpperCase());
  }

  /// OKLab (Björn Ottosson), where equal steps look equal.
  _Lab get _lab {
    final double lr = _linear(r);
    final double lg = _linear(g);
    final double lb = _linear(b);
    double root(double v) => math.pow(v, 1 / 3).toDouble();
    final double l = root(
      0.4122214708 * lr + 0.5363325363 * lg + 0.0514459929 * lb,
    );
    final double m = root(
      0.2119034982 * lr + 0.6806995451 * lg + 0.1073969566 * lb,
    );
    final double s = root(
      0.0883024619 * lr + 0.2817188376 * lg + 0.6299787005 * lb,
    );
    return (
      l: 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
      a: 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
      b: 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
    );
  }

  int get _max => math.max(r, math.max(g, b));
  int get _min => math.min(r, math.min(g, b));
  double get _lightness => (_max + _min) / 510;

  /// Too little colour to have an opposite.
  bool get _isGrey => _max - _min < 8;

  /// The opposite hue at [lightness]. Dull colours get enough saturation to
  /// show it; greys stay grey.
  Rgb _opposite(double lightness) {
    final int spread = _max - _min;
    final double own = _isGrey
        ? 0
        : spread / (255 * (1 - (2 * _lightness - 1).abs()));
    final double saturation = _isGrey ? 0 : own.clamp(0.5, 1);
    final double chroma = (1 - (2 * lightness - 1).abs()) * saturation;
    // Turning the hue by half swaps each channel's place between the extremes.
    int turned(int c) {
      final double place = _isGrey ? 0 : (_max - c) / spread;
      return ((lightness + chroma * (place - 0.5)) * 255).round();
    }

    return Rgb(turned(r), turned(g), turned(b));
  }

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
  ..._families.keys,
  ..._named.keys,
].map((String n) => n.length).reduce(math.max);

final RegExp _wordStart = RegExp('(?<= |^)[a-z]');

/// Typed names are compared without case, spaces and apostrophes.
Map<String, int> _joined(Map<String, int> names) => <String, int>{
  for (final MapEntry<String, int> e in names.entries)
    wordsOnly(e.key.toLowerCase()).replaceAll(' ', ''): e.value,
};
final Map<String, int> _families = _joined(kColourFamilies);
final Map<String, int> _named = _joined(<String, int>{
  ...kNtcColours,
  ...kNamedColours,
});

/// Every name with its place in OKLab, for [Rgb.name].
final List<(String, _Lab)> _namePlaces = <(String, _Lab)>[
  for (final MapEntry<String, int> e in <MapEntry<String, int>>[
    ...kNamedColours.entries,
    ...kColourFamilies.entries,
    ...kNtcColours.entries,
  ])
    (e.key, Rgb.value(e.value)._lab),
];

typedef _Lab = ({double l, double a, double b});

/// A colour name, hexcode or RGB code; null when it is none of them. An
/// unlisted nuance falls back to its last words: `dusty blue` → `blue`.
ColourSeed? parseColour(String typed) {
  final String text = typed.trim().toLowerCase();
  // Before names, except one that is all hex digits: "Ebb" is not #ebb.
  final String? hex = _hex.firstMatch(text)?.group(1);
  if (hex != null && !_named.containsKey(text)) {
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
    final int? family = _families[name];
    final int? value = family ?? _named[name];
    if (value != null) {
      seed = (colour: Rgb.value(value), family: family != null);
    }
  }
  return seed;
}

/// One row, lightest to darkest, all different: [kSwatchesPerRow] colours,
/// or [kFineSwatches] in a [SwatchRow.fine] one.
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

  /// The "narrow colour" row under [seed] on the finest levels: evenly spaced
  /// [gap] apart around it, moved down or up where white or black is close.
  factory SwatchRow.fine(Rgb seed, double gap) {
    final double reach = gap * (kFineSwatches - 1) / 2;
    final double up = seed.distance(Rgb.white);
    final double down = seed.distance(Rgb.black);
    final double middle = up < reach ? up - reach : math.max(0, reach - down);
    final List<Rgb> row = <Rgb>[
      for (int i = 0; i < kFineSwatches; i++)
        _moved(seed, middle + reach - i * gap, up, down),
    ];
    return SwatchRow._(row, <Rgb>[Rgb.white, ...row, Rgb.black]);
  }

  /// [seed] moved [by] towards white, or towards black when negative.
  static Rgb _moved(Rgb seed, double by, double up, double down) => by > 0
      ? seed.towards(Rgb.white, by / up)
      : by < 0
      ? seed.towards(Rgb.black, -by / down)
      : seed;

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
