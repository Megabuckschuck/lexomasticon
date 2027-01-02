import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_defaults.dart';

import '../../helpers/pump_app.dart';

void main() {
  final copy = kDefaultDesignConfig.copy.colour;

  Future<void> tapKey(WidgetTester tester, Key key) async {
    await tester.ensureVisible(find.byKey(key));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(key));
    await tester.pumpAndSettle();
  }

  Future<void> searchColour(WidgetTester tester, String text) async {
    await tester.enterText(find.byKey(UiKeys.colourField), text);
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
  }

  for (final (Size size, double keyboard) in <(Size, double)>[
    (kIpadPortrait, 0),
    (kIpadPortrait, 313),
    (kIpadLandscape, 0),
    (kIpadLandscape, 398),
    (kCompactWindow, 0),
    (kCompactWindow, 300),
  ]) {
    testWidgets('button, rows, results and reuse at $size, $keyboard', (
      tester,
    ) async {
      await pumpLexomasticon(tester, size: size, keyboard: keyboard);
      await tapKey(tester, UiKeys.colourButton);
      expect(find.byKey(UiKeys.colourPage), findsOneWidget);
      expect(find.text(copy.title), findsOneWidget);

      await searchColour(tester, 'arctic blue');
      expect(find.text('#14b8a6'), findsOneWidget);
      expect(find.text('rgb(20, 184, 166)'), findsOneWidget);

      Size block(Key swatch) => tester.getSize(
        find.descendant(
          of: find.byKey(swatch),
          matching: find.byKey(UiKeys.swatchColour),
        ),
      );
      await tapKey(tester, UiKeys.swatch(0, 5));
      expect(find.text(copy.narrow), findsOneWidget);
      final Size small = block(UiKeys.swatch(0, 5));
      for (final String label in <String>[
        copy.reverse,
        copy.selection,
        copy.dark,
        copy.light,
        copy.glossy,
      ]) {
        expect(find.text(label), findsOneWidget);
        expect(block(UiKeys.resultSwatch(label)), small * 2);
        expect(
          find.descendant(
            of: find.byKey(UiKeys.resultSwatch(label)),
            matching: find.text(copy.sample),
          ),
          findsOneWidget,
        );
      }

      // Selection and gloss are the same colour, under one name.
      expect(find.text('Arctic Blue'), findsNWidgets(2));
      expect(find.text(copy.credit), findsOneWidget);
      double fontSize(String text) =>
          tester.widget<Text>(find.text(text).first).style!.fontSize!;
      expect(fontSize('#14b8a6'), lessThan(fontSize(copy.reverse)));

      await tapKey(tester, UiKeys.colourReuse);
      expect(find.byKey(UiKeys.colourResult), findsNothing);
      expect(
        tester
            .widget<TextField>(find.byKey(UiKeys.colourField))
            .controller!
            .text,
        '#14b8a6',
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the gloss never touches the sample text, even on the smallest '
      'swatch with large text', (tester) async {
    final LinearGradient gloss = kDefaultDesignConfig.colors.glossGradient;
    expect(gloss.colors.first.a, greaterThan(0.5));
    expect(gloss.colors.last.a, greaterThan(0.3));
    expect(gloss.colors[2].a, 0);
    expect(gloss.colors[3].a, 0);

    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpLexomasticon(
      tester,
      size: kIpadPortrait,
      config: kDefaultDesignConfig.copyWith(
        sizes: kDefaultDesignConfig.sizes.copyWith(
          swatchWidth: 96,
          swatchHeight: 32,
        ),
      ),
    );
    await tapKey(tester, UiKeys.colourButton);
    await searchColour(tester, '#707070');
    await tapKey(tester, UiKeys.swatch(0, 5));
    final Finder glossy = find.byKey(UiKeys.resultSwatch(copy.glossy));
    final Rect block = tester.getRect(
      find.descendant(of: glossy, matching: find.byKey(UiKeys.swatchColour)),
    );
    final Rect text = tester.getRect(
      find.descendant(of: glossy, matching: find.text(copy.sample)),
    );
    // How far along the corner-to-corner gradient a point lies, 0 to 1.
    double along(Offset p) {
      final Offset d = block.bottomRight - block.topLeft;
      final Offset v = p - block.topLeft;
      return (v.dx * d.dx + v.dy * d.dy) / d.distanceSquared;
    }

    expect(along(text.topLeft), greaterThanOrEqualTo(gloss.stops![2]));
    expect(along(text.bottomRight), lessThanOrEqualTo(gloss.stops![3]));
  });

  testWidgets('typing "Colour search" opens it; an unknown name says so', (
    tester,
  ) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await tester.enterText(find.byKey(UiKeys.searchField), 'Colour search');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.byKey(UiKeys.colourPage), findsOneWidget);
    await searchColour(tester, 'zephyr');
    expect(find.byKey(UiKeys.colourUnknown), findsOneWidget);
  });

  testWidgets('three levels, copy, and typing survives a pick', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map<Object?, Object?>)['text'] as String?;
        }
        return null;
      },
    );
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await tapKey(tester, UiKeys.colourButton);
    await searchColour(tester, 'arctic blue');
    for (int level = 0; level < 3; level++) {
      await tapKey(tester, UiKeys.swatch(level, 3));
    }
    expect(find.byKey(UiKeys.colourRow(2)), findsOneWidget);
    expect(find.byKey(UiKeys.colourRow(3)), findsNothing);
    // Back to the seed itself, then copy it.
    await tapKey(tester, UiKeys.swatch(0, 5));
    await tapKey(tester, UiKeys.colourCopy);
    expect(copied, '#14b8a6');

    final Finder field = find.byKey(UiKeys.colourField);
    await tester.ensureVisible(field);
    await tester.enterText(field, 'crimson');
    await tapKey(tester, UiKeys.swatch(0, 4));
    expect(tester.widget<TextField>(field).controller!.text, 'crimson');
    await tapKey(tester, UiKeys.colourReuse);
    expect(tester.widget<TextField>(field).controller!.text, startsWith('#'));
  });
}
