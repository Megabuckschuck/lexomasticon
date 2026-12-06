import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/features/home/presentation/home_page.dart';
import 'package:lexomasticon/features/poetry/presentation/poetry_page.dart';
import 'package:lexomasticon/features/recent_words/recent_words_cubit.dart';
import 'package:lexomasticon/features/trail/trail_cubit.dart';

import '../../helpers/pump_app.dart';

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(UiKeys.searchField), text);
  await tester.testTextInput.receiveAction(TextInputAction.search);
  await tester.pumpAndSettle();
}

void main() {
  for (final String phrase in <String>['Poetry Corner', 'poetry partner']) {
    testWidgets('typing "$phrase" opens Poetry Corner, no notice', (
      WidgetTester tester,
    ) async {
      await pumpLexomasticon(tester, size: kIpadLandscape);
      await _type(tester, phrase);
      expect(find.byType(PoetryPage), findsOneWidget);
      expect(find.byKey(UiKeys.searchNotice), findsNothing);
    });
  }

  testWidgets('the Home button opens Poetry Corner', (
    WidgetTester tester,
  ) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await tester.tap(find.byKey(UiKeys.poetryButton));
    await tester.pumpAndSettle();
    expect(find.byType(PoetryPage), findsOneWidget);
  });

  testWidgets(
    'one crimson exit, no trail arrows; X returns Home; trail and Recent '
    'History untouched',
    (WidgetTester tester) async {
      await pumpLexomasticon(tester, size: kIpadLandscape);
      // A word first, so there is a trail and a history to protect.
      await _type(tester, 'epicheirema');
      final BuildContext ctx = tester.element(find.byType(Scaffold).last);
      final TrailState trailBefore = ctx.read<TrailCubit>().state;
      final List<String> historyBefore = ctx
          .read<RecentWordsCubit>()
          .state
          .map((RecentWord r) => r.word)
          .toList();
      expect(historyBefore, isNotEmpty);
      await tester.tap(find.byKey(UiKeys.homeAnchor));
      await tester.pumpAndSettle();

      await _type(tester, 'Poetry Corner');
      expect(find.byKey(UiKeys.poetryExit), findsOneWidget);
      expect(find.byKey(UiKeys.exitButton), findsNothing);
      expect(find.byKey(UiKeys.navBack), findsNothing);
      expect(find.byKey(UiKeys.navForward), findsNothing);

      await tester.tap(find.byKey(UiKeys.poetryExit));
      await tester.pumpAndSettle();
      expect(find.byType(PoetryPage), findsNothing);
      expect(find.byType(HomePage), findsOneWidget);
      final BuildContext home = tester.element(find.byType(HomePage));
      expect(home.read<TrailCubit>().state, trailBefore);
      expect(
        home.read<RecentWordsCubit>().state.map((RecentWord r) => r.word),
        historyBefore,
      );
    },
  );
}
