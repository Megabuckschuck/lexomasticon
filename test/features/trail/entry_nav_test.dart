import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_defaults.dart';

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

/// deception, then epicheirema opened from Recent History on its page.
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
    expect(find.byKey(UiKeys.navBack), findsNothing);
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
    expect(_enabled(tester, UiKeys.navBack), isFalse);
    expect(_enabled(tester, UiKeys.navForward), isTrue);

    await _tap(tester, UiKeys.navForward);
    expect(_title(tester), 'epicheirema');
    expect(_enabled(tester, UiKeys.navForward), isFalse);
    // Still one page above home.
    expect(find.byKey(UiKeys.entryTitle, skipOffstage: false), findsOneWidget);
  });

  testWidgets('X goes home and ends the trail', (tester) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await _twoWordTrail(tester);
    await _tap(tester, UiKeys.exitButton);
    expect(find.byKey(UiKeys.searchBubble), findsOneWidget);
    await _search(tester, 'justice');
    expect(_title(tester), 'justice');
    expect(_enabled(tester, UiKeys.navBack), isFalse);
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

  testWidgets('Return to Root jumps to the first word', (tester) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    expect(find.byKey(UiKeys.rootButton), findsNothing);
    await _search(tester, 'deception');
    expect(_enabled(tester, UiKeys.rootButton), isFalse);

    await pumpLexomasticon(tester, size: kIpadPortrait);
    await _twoWordTrail(tester);
    expect(_enabled(tester, UiKeys.rootButton), isTrue);
    expect(
      tester.getSemantics(find.byKey(UiKeys.rootButton)),
      isSemantics(label: _copy.rootSemanticsLine('deception'), isButton: true),
    );
    await _tap(tester, UiKeys.rootButton);
    expect(_title(tester), 'deception');
    expect(_enabled(tester, UiKeys.rootButton), isFalse);
    // The words after the root stay reachable.
    expect(_enabled(tester, UiKeys.navForward), isTrue);
  });

  testWidgets('Home stays centred with Return to Root beside it', (
    tester,
  ) async {
    for (final size in <Size>[kIpadPortrait, kIpadLandscape, kCompactWindow]) {
      await pumpLexomasticon(tester, size: size);
      final homeOnHub = tester.getRect(find.byKey(UiKeys.homeAnchor));
      await _search(tester, 'deception');
      final home = tester.getRect(find.byKey(UiKeys.homeAnchor));
      final root = tester.getRect(find.byKey(UiKeys.rootButton));
      final counter = tester.getRect(find.byKey(UiKeys.entryCounter));
      expect(home, homeOnHub, reason: '$size');
      expect(root.right, lessThanOrEqualTo(home.left), reason: '$size');
      expect(root.overlaps(counter), isFalse, reason: '$size');
      expect(tester.takeException(), isNull, reason: '$size');
    }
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
