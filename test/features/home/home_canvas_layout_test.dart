import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/app/ui_keys.dart';

import '../../helpers/pump_app.dart';

class _Scenario {
  const _Scenario(this.name, this.size, this.keyboard);

  final String name;
  final Size size;

  /// Software-keyboard height used for the "keyboard on" run.
  final double keyboard;
}

const List<_Scenario> _scenarios = <_Scenario>[
  _Scenario('portrait', kIpadPortrait, 313),
  _Scenario('landscape', kIpadLandscape, 398),
  _Scenario('compact window', kCompactWindow, 300),
];

// Geometry is asserted relative to measured rects only: the test font is not
// SF Pro, so absolute glyph widths would be meaningless.
void main() {
  final config = kCanopyOnConfig;

  for (final scenario in _scenarios) {
    for (final keyboard in <double>[0, scenario.keyboard]) {
      final size = scenario.size;
      final label =
          '${scenario.name} ${size.width.toInt()}x${size.height.toInt()}, '
          'keyboard ${keyboard.toInt()}';

      testWidgets('layout: $label', (tester) async {
        await pumpLexomasticon(
          tester,
          config: config,
          size: size,
          keyboard: keyboard,
        );

        if (keyboard > 0) {
          await tester.tap(find.byKey(UiKeys.searchField));
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.byKey(UiKeys.searchBubble));
          await tester.pumpAndSettle();
        }

        for (final key in <Key>[
          UiKeys.canopy,
          UiKeys.canopyLink('link1'),
          UiKeys.flavourText,
          UiKeys.centerStage,
          UiKeys.title,
          UiKeys.tagline,
          UiKeys.searchBubble,
          UiKeys.searchField,
          UiKeys.groundLayer,
          UiKeys.homeAnchor,
          UiKeys.recentWordsButton,
          UiKeys.entryCounter,
        ]) {
          expect(find.byKey(key), findsOneWidget, reason: '$key');
        }

        final canopy = tester.getRect(find.byKey(UiKeys.canopy));
        final title = tester.getRect(find.byKey(UiKeys.title));
        final tagline = tester.getRect(find.byKey(UiKeys.tagline));
        final bubble = tester.getRect(find.byKey(UiKeys.searchBubble));
        final ground = tester.getRect(find.byKey(UiKeys.groundLayer));
        final home = tester.getRect(find.byKey(UiKeys.homeAnchor));
        final counter = tester.getRect(find.byKey(UiKeys.entryCounter));
        final history = tester.getRect(find.byKey(UiKeys.recentWordsButton));
        final centreX = size.width / 2;

        // Centred stack.
        expect(title.center.dx, closeTo(centreX, 2), reason: 'title centre');
        expect(tagline.center.dx, closeTo(centreX, 2), reason: 'tagline');
        expect(bubble.center.dx, closeTo(centreX, 2), reason: 'bubble');

        // Tagline flush under the title; double-space gap to the bubble.
        expect(tagline.top - title.bottom, lessThanOrEqualTo(2));
        expect(
          bubble.top - tagline.bottom,
          closeTo(config.headerToSearchGap, 1),
        );

        // Bubble width follows the stage formula (plan section 4.4).
        final stageWidth = math.min(
          config.layout.contentMaxWidth,
          size.width - 2 * config.spacing.screenHorizontal,
        );
        final expectedBubble = math.min(
          config.sizes.searchMaxWidth,
          config.layout.searchWidthFraction * stageWidth,
        );
        expect(bubble.width, closeTo(expectedBubble, 1));

        // Ground Layer: Home and counter never overlap; counter at the
        // right margin.
        expect(home.overlaps(counter), isFalse);
        expect(history.overlaps(counter), isFalse);
        expect(history.overlaps(home), isFalse);
        expect(
          size.width - counter.right,
          lessThanOrEqualTo(config.spacing.groundHorizontal + 2),
        );
        expect(counter.right, lessThanOrEqualTo(size.width));

        if (keyboard == 0) {
          expect(canopy.bottom, lessThanOrEqualTo(title.top));
          expect(title.top, greaterThanOrEqualTo(size.height * 0.25));
          expect(title.top, lessThanOrEqualTo(size.height * 0.45));
          expect(ground.bottom, closeTo(size.height, 1));
        } else {
          // Home stays visible above the keyboard, and the focused bubble is
          // on screen above both the keyboard and the Ground Layer.
          final keyboardTop = size.height - keyboard;
          expect(home.bottom, lessThanOrEqualTo(keyboardTop));
          expect(ground.bottom, lessThanOrEqualTo(keyboardTop + 1));
          expect(bubble.bottom, lessThanOrEqualTo(keyboardTop));
          expect(bubble.bottom, lessThanOrEqualTo(ground.top + 1));
          expect(bubble.top, greaterThanOrEqualTo(canopy.bottom - 1));
        }

        expect(tester.takeException(), isNull);
      });

      testWidgets('entry layout (deception): $label', (tester) async {
        await pumpLexomasticon(
          tester,
          config: config,
          size: size,
          keyboard: keyboard,
        );
        await tester.enterText(find.byKey(UiKeys.searchField), 'deception');
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'no overflow');

        final title = tester.getRect(find.byKey(UiKeys.entryTitle));
        final ground = tester.getRect(find.byKey(UiKeys.groundLayer));
        final canopy = tester.getRect(find.byKey(UiKeys.canopy));
        expect(title.center.dx, closeTo(size.width / 2, 2), reason: 'title');
        expect(title.top, greaterThanOrEqualTo(canopy.bottom));
        expect(ground.bottom, lessThanOrEqualTo(size.height - keyboard + 1));
        expect(find.byKey(UiKeys.homeAnchor), findsOneWidget);

        // The long definition scrolls; the button below it can be reached
        // above the Ground Layer, which stays pinned.
        await tester.scrollUntilVisible(
          find.byKey(UiKeys.worksButton),
          100,
          scrollable: find.descendant(
            of: find.byKey(UiKeys.entryScroll),
            matching: find.byType(Scrollable),
          ),
        );
        final works = tester.getRect(find.byKey(UiKeys.worksButton));
        expect(works.bottom, lessThanOrEqualTo(ground.top + 1));
        expect(tester.getRect(find.byKey(UiKeys.groundLayer)), ground);
        expect(tester.takeException(), isNull);
      });

      for (final word in <String>['epicheirema', 'deception']) {
        testWidgets('works layout ($word): $label', (tester) async {
          await pumpLexomasticon(
            tester,
            config: config,
            size: size,
            keyboard: keyboard,
          );
          await tester.enterText(find.byKey(UiKeys.searchField), word);
          await tester.testTextInput.receiveAction(TextInputAction.search);
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.byKey(UiKeys.worksButton));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(UiKeys.worksButton));
          await tester.pumpAndSettle();
          expect(find.byKey(UiKeys.worksView), findsOneWidget);
          expect(tester.takeException(), isNull, reason: 'no overflow');

          final title = tester.getRect(find.byKey(UiKeys.entryTitle));
          final flavour = tester.getRect(find.byKey(UiKeys.flavourText));
          final ground = tester.getRect(find.byKey(UiKeys.groundLayer));
          for (final key in <Key>[
            UiKeys.navBack,
            UiKeys.exitButton,
            UiKeys.navForward,
          ]) {
            final r = tester.getRect(find.byKey(key));
            expect(r.overlaps(title), isFalse, reason: '$key vs title');
            expect(r.overlaps(flavour), isFalse, reason: '$key vs flavour');
          }
          final home = tester.getRect(find.byKey(UiKeys.homeAnchor));
          final counter = tester.getRect(find.byKey(UiKeys.entryCounter));
          expect(home.overlaps(counter), isFalse);
          expect(ground.bottom, lessThanOrEqualTo(size.height - keyboard + 1));

          // The closing button at the end is reachable above the Ground
          // Layer.
          await tester.scrollUntilVisible(
            find.byKey(UiKeys.worksButton),
            200,
            scrollable: find.descendant(
              of: find.byKey(UiKeys.entryScroll),
              matching: find.byType(Scrollable),
            ),
          );
          final end = tester.getRect(find.byKey(UiKeys.worksButton));
          expect(end.bottom, lessThanOrEqualTo(ground.top + 1));
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  testWidgets('a long entry is taller than a compact window and scrolls', (
    tester,
  ) async {
    await pumpLexomasticon(tester, config: config, size: kCompactWindow);
    await tester.enterText(find.byKey(UiKeys.searchField), 'deception');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    final position = tester
        .state<ScrollableState>(
          find.descendant(
            of: find.byKey(UiKeys.entryScroll),
            matching: find.byType(Scrollable),
          ),
        )
        .position;
    expect(position.maxScrollExtent, greaterThan(0));
  });

  testWidgets('a title narrower than its box stays flush with the tagline', (
    tester,
  ) async {
    await pumpLexomasticon(
      tester,
      size: kIpadLandscape,
      config: config.copyWith(copy: config.copy.copyWith(title: 'Ab')),
    );

    final title = tester.getRect(find.byKey(UiKeys.title));
    final tagline = tester.getRect(find.byKey(UiKeys.tagline));
    expect(title.height, closeTo(config.typography.titleFontSize, 1));
    expect(tagline.top - title.bottom, lessThanOrEqualTo(2));
    expect(title.center.dx, closeTo(kIpadLandscape.width / 2, 2));
  });

  // The engine spreads letter spacing half before and half after each glyph,
  // so the tracked text is already symmetric; any extra padding shifts the
  // drawn title off centre (seen on the iPad as half the tracking, ~12 px).
  testWidgets('the tracked title text itself is centred', (tester) async {
    await pumpLexomasticon(tester, config: config, size: kIpadLandscape);
    final text = tester.getRect(
      find.descendant(
        of: find.byKey(UiKeys.title),
        matching: find.byType(RichText),
      ),
    );
    expect(text.center.dx, closeTo(kIpadLandscape.width / 2, 1));
  });
}
