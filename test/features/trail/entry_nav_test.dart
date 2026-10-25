import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_defaults.dart';
import 'package:lexomasticon/features/canvas/presentation/canopy/canopy_link_row.dart';

import '../../helpers/pump_app.dart';

final _copy = kDefaultDesignConfig.copy;
final _colors = kDefaultDesignConfig.colors;

Future<void> _search(WidgetTester tester, String word) async {
  await tester.enterText(
    find.byKey(UiKeys.searchField, skipOffstage: false),
    word,
  );
  await tester.testTextInput.receiveAction(TextInputAction.search);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Key key) async {
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
}

String _title(WidgetTester tester) {
  final widget = tester.widget<Text>(find.byKey(UiKeys.entryTitle));
  return widget.data ?? widget.textSpan!.toPlainText();
}

bool _enabled(WidgetTester tester, Key key) =>
    tester.widget<TextButton>(find.byKey(key)).onPressed != null;

Color? _iconColor(WidgetTester tester, Key key) => tester
    .widget<Icon>(
      find.descendant(of: find.byKey(key), matching: find.byType(Icon)),
    )
    .color;

/// epicheirema, deception, then epicheirema again from Recent History.
Future<void> _twoWordTrail(WidgetTester tester) async {
  await _search(tester, 'epicheirema');
  await _tap(tester, UiKeys.homeAnchor);
  await _search(tester, 'deception');
  await _tap(tester, UiKeys.recentWordsButton);
  await _tap(tester, UiKeys.recentWord('epicheirema'));
}

void main() {
  testWidgets('the first word: < and > are greyed out, X is live', (
    tester,
  ) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    // Home before any word: the bar is there, greyed out, with no X.
    expect(_enabled(tester, UiKeys.navBack), isFalse);
    expect(_enabled(tester, UiKeys.navForward), isFalse);
    expect(find.byKey(UiKeys.exitButton), findsNothing);
    await _search(tester, 'deception');
    expect(_enabled(tester, UiKeys.navBack), isFalse);
    expect(_enabled(tester, UiKeys.navForward), isFalse);
    expect(_enabled(tester, UiKeys.exitButton), isTrue);
    expect(_iconColor(tester, UiKeys.navBack), _colors.navDisabled);
    expect(_iconColor(tester, UiKeys.navForward), _colors.navDisabled);
    expect(_iconColor(tester, UiKeys.exitButton), _colors.textPrimary);
  });

  testWidgets('< steps back, > steps forward again, then greys out', (
    tester,
  ) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await _twoWordTrail(tester);
    expect(_title(tester), 'epicheirema');
    expect(_enabled(tester, UiKeys.navBack), isTrue);
    expect(_enabled(tester, UiKeys.navForward), isFalse);

    await _tap(tester, UiKeys.navBack);
    expect(_title(tester), 'deception');
    expect(_enabled(tester, UiKeys.navForward), isTrue);
    await _tap(tester, UiKeys.navBack);
    expect(_title(tester), 'epicheirema');
    expect(_enabled(tester, UiKeys.navBack), isFalse);

    await _tap(tester, UiKeys.navForward);
    expect(_title(tester), 'deception');

    await _tap(tester, UiKeys.navForward);
    expect(_title(tester), 'epicheirema');
    expect(_enabled(tester, UiKeys.navForward), isFalse);
    // Still one page above home.
    expect(find.byKey(UiKeys.entryTitle, skipOffstage: false), findsOneWidget);
  });

  testWidgets('X goes home and keeps the trail; < on Home reopens it', (
    tester,
  ) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await _twoWordTrail(tester);
    await _tap(tester, UiKeys.exitButton);
    expect(find.byKey(UiKeys.searchBubble), findsOneWidget);
    expect(find.byKey(UiKeys.exitButton), findsNothing);
    expect(_enabled(tester, UiKeys.navForward), isFalse);

    await _tap(tester, UiKeys.navBack);
    expect(_title(tester), 'epicheirema');
    expect(_enabled(tester, UiKeys.navForward), isFalse);

    // A new search from Home adds to the trail.
    await _tap(tester, UiKeys.homeAnchor);
    await _search(tester, 'justice');
    expect(_title(tester), 'justice');
    await _tap(tester, UiKeys.navBack);
    expect(_title(tester), 'epicheirema');
  });

  testWidgets('the bar on Home stays clear of the links and title', (
    tester,
  ) async {
    for (final size in <Size>[kIpadPortrait, kIpadLandscape, kCompactWindow]) {
      // Canopy links and flavour text on: the busiest top margin.
      await pumpLexomasticon(tester, size: size, config: kCanopyOnConfig);
      final bar = tester
          .getRect(find.byKey(UiKeys.navBack))
          .expandToInclude(tester.getRect(find.byKey(UiKeys.navForward)));
      for (final key in <Key>[UiKeys.flavourText, UiKeys.title]) {
        final r = tester.getRect(find.byKey(key));
        expect(bar.overlaps(r), isFalse, reason: '$size: $key $r vs $bar');
      }
      for (final link in tester.widgetList(
        find.descendant(
          of: find.byType(CanopyLinkRow),
          matching: find.byType(TextButton),
        ),
      )) {
        final r = tester.getRect(find.byWidget(link));
        expect(bar.overlaps(r), isFalse, reason: '$size: link $r vs $bar');
      }
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('the bar reads well to VoiceOver', (tester) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await _twoWordTrail(tester);
    expect(
      tester.getSemantics(find.byKey(UiKeys.navBack)),
      isSemantics(label: _copy.navBackSemanticsLabel, isButton: true),
    );
    expect(
      tester.getSemantics(find.byKey(UiKeys.navForward)),
      isSemantics(label: _copy.navForwardSemanticsLabel, isButton: true),
    );
  });

  testWidgets('the bar stays clear of a long title', (tester) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await _search(tester, 'behavioural-continuum-map-1-to-15');
    final title = tester.getRect(find.byKey(UiKeys.entryTitle));
    for (final key in <Key>[
      UiKeys.navBack,
      UiKeys.exitButton,
      UiKeys.navForward,
    ]) {
      final r = tester.getRect(find.byKey(key));
      expect(r.overlaps(title), isFalse, reason: '$key $r vs $title');
    }
  });
}
