import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/features/colour/colour_cubit.dart';
import 'package:lexomasticon/features/colour/domain/colour_names.dart';
import 'package:lexomasticon/features/colour/domain/swatches.dart';

int _sum(Rgb c) => c.r + c.g + c.b;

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
            for (int level = 2; level <= kSwatchLevels; level++) {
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
      for (int level = 2; level <= kSwatchLevels; level++) {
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

  test('the five results match his worked example', () {
    expect(teal.reverse.hex, '#eb4759');
    void near(Rgb a, Rgb b) {
      expect(a.r, closeTo(b.r, 3));
      expect(a.g, closeTo(b.g, 3));
      expect(a.b, closeTo(b.b, 3));
    }

    near(teal.darkHue, const Rgb.value(0x062824));
    near(teal.lightHue, const Rgb.value(0xe6faf7));
    expect(teal.code, 'rgb(20, 184, 166)');
  });

  group('ColourCubit', () {
    late ColourCubit cubit;
    setUp(() => cubit = ColourCubit());
    tearDown(() => cubit.close());

    test('narrows to five levels, then stops', () {
      cubit.search('arctic blue');
      for (int level = 0; level < kSwatchLevels; level++) {
        expect(cubit.state.rows, hasLength(level + 1));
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
