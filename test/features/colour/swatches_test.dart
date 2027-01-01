import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/features/colour/colour_cubit.dart';
import 'package:lexomasticon/features/colour/domain/colour_names.dart';
import 'package:lexomasticon/features/colour/domain/ntc_colour_names.dart';
import 'package:lexomasticon/features/colour/domain/swatches.dart';

int _sum(Rgb c) => c.r + c.g + c.b;
int _spread(Rgb c) =>
    <int>[c.r, c.g, c.b].reduce(math.max) -
    <int>[c.r, c.g, c.b].reduce(math.min);

void _expectRow(SwatchRow row, String why) {
  expect(row.swatches, hasLength(kSwatchesPerRow), reason: why);
  expect(row.swatches.toSet(), hasLength(kSwatchesPerRow), reason: why);
  for (int i = 1; i < kSwatchesPerRow; i++) {
    expect(
      _sum(row.swatches[i]),
      lessThan(_sum(row.swatches[i - 1])),
      reason: '$why: swatch $i is darker than the one before',
    );
  }
}

final Set<String> _known = <String>{
  for (final String n in <String>[
    ...kColourFamilies.keys,
    ...kNamedColours.keys,
  ])
    n.replaceAll(' ', ''),
};

void main() {
  const Rgb teal = Rgb(20, 184, 166);

  group('parseColour', () {
    test('his examples', () {
      expect(parseColour('Arctic Blue'), (colour: teal, family: false));
      expect(parseColour('#0284c7')?.colour, const Rgb(2, 132, 199));
      expect(parseColour('rgb(2, 132, 199)')?.colour, const Rgb(2, 132, 199));
      expect(parseColour('canary yellow')?.family, isFalse);
      expect(parseColour('crimson')?.colour.hex, '#dc143c');
      for (final String family in <String>['blue', 'green', 'orange']) {
        expect(parseColour(family)?.family, isTrue, reason: family);
      }
    });

    test('loose codes, grey/gray, and an unlisted nuance', () {
      expect(parseColour('14B8A6')?.colour, teal);
      expect(parseColour('#fff')?.colour, Rgb.white);
      expect(parseColour('20 184 166')?.colour, teal);
      expect(parseColour('gray'), parseColour('grey'));
      expect(parseColour('dark slate gray'), parseColour('darkslategrey'));
      expect(parseColour('dusty blue'), parseColour('blue'));
    });

    test('a pasted paragraph is quick, known ending or not', () {
      final String long = 'lorem ipsum ' * 50000;
      final Stopwatch watch = Stopwatch()..start();
      expect(parseColour(long), isNull);
      expect(parseColour('$long arctic blue')?.colour, teal);
      expect(watch.elapsed, lessThan(const Duration(seconds: 5)));
    });

    test('not a colour', () {
      for (final String s in <String>['', 'zephyr', 'rgb(300, 0, 0)', '#12']) {
        expect(parseColour(s), isNull, reason: s);
      }
    });
  });

  group('rows', () {
    test('level 1: 5 lighter, the colour, 6 darker', () {
      final SwatchRow row = SwatchRow.first((colour: teal, family: false));
      _expectRow(row, 'teal');
      expect(row.swatches[5], teal);
    });

    test('every known colour, and black and white, fills every level', () {
      for (final (bool family, Iterable<int> values) in <(bool, Iterable<int>)>[
        (true, kColourFamilies.values),
        (false, kNamedColours.values.toSet()),
      ]) {
        for (final int v in values) {
          final Rgb c = Rgb.value(v);
          for (final int pick in <int>[0, 5, 11]) {
            SwatchRow row = SwatchRow.first((colour: c, family: family));
            _expectRow(row, '$c level 1');
            for (int level = 2; level <= 2; level++) {
              row = row.narrow(pick);
              _expectRow(row, '$c family $family pick $pick level $level');
            }
          }
        }
      }
    });

    test('level 2 stays between the neighbours', () {
      final SwatchRow first = SwatchRow.first((colour: teal, family: false));
      final SwatchRow second = first.narrow(5);
      expect(_sum(second.swatches.first), lessThan(_sum(first.swatches[4])));
      expect(_sum(second.swatches.last), greaterThan(_sum(first.swatches[6])));
    });
  });

  test('a row passes its fence only when 12 colours cannot fit', () {
    for (final int v in <int>[
      0xf9f9f9,
      0x060606,
      0xf0ffff,
      0x00ffff,
      ...kColourFamilies.values,
      ...kNamedColours.values,
    ]) {
      SwatchRow row = SwatchRow.first((colour: Rgb.value(v), family: false));
      Rgb? seed;
      for (int level = 2; level <= 2; level++) {
        final SwatchRow next = row.narrow(5);
        final int lightest = _sum(row.swatches[4]);
        // Under level 1, the row's own seed sits between swatches 5 and 6.
        final int darkest = _sum(seed ?? row.swatches[6]);
        // 12 colours and the seed need 14 steps between the two fences.
        if (lightest - darkest >= 14) {
          expect(
            _sum(next.swatches.first) < lightest &&
                _sum(next.swatches.last) > darkest,
            isTrue,
            reason: '${Rgb.value(v)} level $level: ${next.swatches}',
          );
        }
        seed = row.swatches[5];
        row = next;
      }
    }
  });

  test('fine rows: 4 swatches the eye can tell apart, around the choice', () {
    for (final int v in <int>[
      0xffffff,
      0x000000,
      0xfefefe,
      0x010101,
      ...kColourFamilies.values,
      ...kNamedColours.values,
    ]) {
      final Rgb seed = Rgb.value(v);
      for (final double gap in kFineGaps.values) {
        final List<Rgb> row = SwatchRow.fine(seed, gap).swatches;
        expect(row, hasLength(kFineSwatches));
        for (int i = 1; i < row.length; i++) {
          expect(_sum(row[i]), lessThan(_sum(row[i - 1])), reason: '$seed');
          expect(
            row[i].distance(row[i - 1]),
            greaterThan(gap * 0.6),
            reason: '$seed gap $gap: $row',
          );
        }
        expect(seed.distance(row.first), lessThan(gap * 3 + 1));
        expect(seed.distance(row.last), lessThan(gap * 3 + 1));
      }
    }
  });

  group('names', () {
    test('every name can be typed, with or without its spaces', () {
      for (final MapEntry<String, int> e in <String, int>{
        for (final MapEntry<String, int> n in kNtcColours.entries)
          // Ours win on a clash.
          if (!_known.contains(n.key.toLowerCase().replaceAll(' ', '')))
            n.key: n.value,
        ...kNamedColours,
      }.entries) {
        for (final String typed in <String>[e.key, e.key.replaceAll(' ', '')]) {
          expect(parseColour(typed)?.colour, Rgb.value(e.value), reason: typed);
        }
      }
    });

    test('a colour goes by the closest one, in the right hue', () {
      expect(parseColour('#ebb')?.colour.hex, '#eebbbb'); // not "Ebb"
      expect(teal.name, 'Arctic Blue');
      // His two screenshots of a colour name website (1 Jan).
      expect(const Rgb.value(0xfcd432).name, 'Bright Sun');
      expect(const Rgb.value(0x032bcd).name, contains('Blue'));
      expect(const Rgb.value(0x000081).name, 'Navy');
      expect(const Rgb.value(0xdc143c).name, 'Crimson');
      expect(const Rgb.value(0x20b2aa).name, 'Light Sea Green');
    });
  });

  group('results', () {
    final List<Rgb> all = <Rgb>[
      for (final int v in <int>[
        ...kColourFamilies.values,
        ...kNamedColours.values,
      ])
        ...SwatchRow.first((colour: Rgb.value(v), family: false)).swatches,
    ];

    test('reverse matches his worked example', () {
      expect(teal.reverse.hex, '#eb4759');
      expect(teal.code, 'rgb(20, 184, 166)');
    });

    test('a colour never gives near white, near black or grey', () {
      for (final Rgb c in all.where((Rgb c) => _spread(c) >= 8)) {
        for (final Rgb r in <Rgb>[c.reverse, c.darkHue, c.lightHue]) {
          expect(_spread(r), greaterThan(30), reason: '$c gives $r');
        }
      }
    });

    test('the hue is the opposite one', () {
      // Teal: red is its weakest channel, so the strongest of the results.
      for (final Rgb r in <Rgb>[teal.reverse, teal.darkHue, teal.lightHue]) {
        expect(r.r, greaterThan(math.max(r.g, r.b)), reason: '$r');
      }
    });

    test('sample text is readable on every result', () {
      for (final Rgb c in <Rgb>[...all, Rgb.white, Rgb.black]) {
        for (final Rgb r in <Rgb>[c, c.reverse, c.darkHue, c.lightHue]) {
          expect(
            r.contrast(c.inkOn(r)),
            greaterThan(3),
            reason: '$c: text on $r',
          );
        }
      }
    });
  });

  group('ColourCubit', () {
    late ColourCubit cubit;
    setUp(() => cubit = ColourCubit());
    tearDown(() => cubit.close());

    test('rows of 12, 12, 4 and 4, then no more', () {
      cubit.search('arctic blue');
      for (int level = 0; level < kSwatchLevels; level++) {
        expect(cubit.state.rows, hasLength(level + 1));
        expect(
          cubit.state.rows.last.swatches,
          hasLength(level < 2 ? kSwatchesPerRow : kFineSwatches),
        );
        cubit.pick(level, 3);
      }
      expect(cubit.state.rows, hasLength(kSwatchLevels));
      expect(cubit.state.selection, cubit.state.rows.last.swatches[3]);
    });

    test('picking again higher up drops the rows below', () {
      cubit
        ..search('blue')
        ..pick(0, 3)
        ..pick(1, 3)
        ..pick(0, 8);
      expect(cubit.state.rows, hasLength(2));
      expect(cubit.state.picks, <int>[8]);
    });

    test('reuse starts again from the chosen hexcode', () {
      cubit
        ..search('arctic blue')
        ..pick(0, 5)
        ..reuse();
      expect(cubit.state.query, '#14b8a6');
      expect(cubit.state.rows, hasLength(1));
      expect(cubit.state.picks, isEmpty);
    });

    test('unknown and empty text', () {
      cubit.search('zephyr');
      expect(cubit.state.unknown, isTrue);
      cubit.search(' ');
      expect(cubit.state.unknown, isFalse);
    });
  });
}
