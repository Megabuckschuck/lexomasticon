import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_defaults.dart';
import 'package:lexomasticon/features/images/image_search.dart';

import '../../helpers/pump_app.dart';

final _copy = kDefaultDesignConfig.copy;

class _FakeSearch implements ImageSearch {
  _FakeSearch(this.result);

  final Future<List<Uri>> Function() result;
  final List<(String, int)> calls = <(String, int)>[];

  @override
  Future<List<Uri>> search(String query, {required int count}) {
    calls.add((query, count));
    return result();
  }
}

Future<void> _openDeception(WidgetTester tester) async {
  await tester.enterText(
    find.byKey(UiKeys.searchField, skipOffstage: false),
    'deception',
  );
  await tester.testTextInput.receiveAction(TextInputAction.search);
  await tester.pumpAndSettle();
}

Future<void> _tapImages(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(UiKeys.imagesButton));
  await tester.tap(find.byKey(UiKeys.imagesButton));
  await tester.pumpAndSettle();
}

String _notice(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(UiKeys.imagesNotice)).data!;

void main() {
  testWidgets('without a key See Images says where to add one', (tester) async {
    await pumpLexomasticon(tester, size: kIpadPortrait);
    await _openDeception(tester);
    expect(find.text(_copy.entryImagesButton), findsOneWidget);
    expect(
      tester.widget<Text>(find.text(_copy.entryImagesButton)).style?.color,
      kDefaultDesignConfig.accentColor,
    );
    await _tapImages(tester);
    expect(_notice(tester), _copy.imagesNeedKey);
    expect(find.text(_copy.entryImagesHide), findsOneWidget);
  });

  testWidgets('with a key it shows one tile per picture; a second tap hides '
      'them', (tester) async {
    final search = _FakeSearch(
      () async => <Uri>[
        for (int i = 0; i < 5; i++) Uri.parse('https://example.test/$i.jpg'),
      ],
    );
    String? usedKey;
    await pumpLexomasticon(
      tester,
      size: kIpadPortrait,
      imageKey: 'k',
      imageSearch: (key) {
        usedKey = key;
        return search;
      },
    );
    await _openDeception(tester);
    await _tapImages(tester);
    expect(usedKey, 'k');
    expect(search.calls, <(String, int)>[('deception', 5)]);
    expect(find.byKey(UiKeys.imagesGrid), findsOneWidget);
    expect(find.byType(Image), findsNWidgets(5));
    await _tapImages(tester);
    expect(find.byKey(UiKeys.imagesGrid), findsNothing);
  });

  testWidgets('a failed search and an empty one each say so', (tester) async {
    bool fail = true;
    final search = _FakeSearch(
      () async => fail ? throw Exception('offline') : <Uri>[],
    );
    await pumpLexomasticon(
      tester,
      size: kIpadPortrait,
      imageKey: 'k',
      imageSearch: (_) => search,
    );
    await _openDeception(tester);
    await _tapImages(tester);
    expect(_notice(tester), _copy.imagesFailed);
    fail = false;
    await _tapImages(tester);
    await _tapImages(tester);
    expect(_notice(tester), _copy.imagesNone);
  });
}
