import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_defaults.dart';
import 'package:lexomasticon/features/images/image_search.dart';
import 'package:lexomasticon/features/images/presentation/see_images.dart';

import '../../helpers/pump_app.dart';

final _copy = kDefaultDesignConfig.copy;

class _FakeSearch implements ImageSearch {
  _FakeSearch(this.result);

  final Future<List<FoundImage>> Function() result;
  final List<(String, int)> calls = <(String, int)>[];

  @override
  Future<List<FoundImage>> search(String query, {required int count}) {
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
      () async => <FoundImage>[
        for (int i = 0; i < 5; i++)
          (
            thumbnail: Uri.parse('https://example.test/$i.jpg'),
            title: 'Picture $i',
            site: 'site$i.test',
            page: Uri.parse('https://site$i.test/page'),
          ),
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
    // Each picture has its page title and site under it.
    expect(find.text('Picture 0'), findsOneWidget);
    expect(find.text('site4.test'), findsOneWidget);
    final pic = tester.getRect(
      find.descendant(
        of: find.byKey(UiKeys.imageTile(0)),
        matching: find.byType(Image),
      ),
    );
    expect(tester.getRect(find.text('Picture 0')).top, greaterThan(pic.bottom));

    // A tap shows it larger with a link to its page; Close returns.
    await tester.tap(find.byKey(UiKeys.imageTile(2)));
    await tester.pumpAndSettle();
    final detail = find.byKey(UiKeys.imageDetail);
    expect(detail, findsOneWidget);
    expect(
      find.descendant(of: detail, matching: find.text('Picture 2')),
      findsOneWidget,
    );
    // Open source page opens that picture's page; a failure says so.
    final opened = <Uri>[];
    var result = true;
    final realOpen = SeeImages.openPage;
    addTearDown(() => SeeImages.openPage = realOpen);
    SeeImages.openPage = (page) async {
      opened.add(page);
      return result;
    };
    await tester.tap(find.byKey(UiKeys.imageOpenSource));
    await tester.pumpAndSettle();
    expect(opened, <Uri>[Uri.parse('https://site2.test/page')]);
    expect(find.byKey(UiKeys.imageOpenFailed), findsNothing);
    result = false;
    await tester.tap(find.byKey(UiKeys.imageOpenSource));
    await tester.pumpAndSettle();
    expect(find.text(_copy.imagesOpenFailed), findsOneWidget);
    SeeImages.openPage = (_) async => throw Exception('no Safari');
    await tester.tap(find.byKey(UiKeys.imageOpenSource));
    await tester.pumpAndSettle();
    expect(find.text(_copy.imagesOpenFailed), findsOneWidget);
    await tester.tap(find.text(_copy.imagesClose));
    await tester.pumpAndSettle();
    expect(detail, findsNothing);

    await _tapImages(tester);
    expect(find.byKey(UiKeys.imagesGrid), findsNothing);
  });

  testWidgets('a failed search and an empty one each say so', (tester) async {
    bool fail = true;
    final search = _FakeSearch(
      () async => fail ? throw Exception('offline') : <FoundImage>[],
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
  testWidgets('in a compact window with 10 pictures each tile stays '
      'tappable', (tester) async {
    final config = kDefaultDesignConfig.copyWith(
      layout: kDefaultDesignConfig.layout.copyWith(imageCount: 10),
    );
    final search = _FakeSearch(
      () async => <FoundImage>[
        for (int i = 0; i < 10; i++)
          (
            thumbnail: Uri.parse('https://example.test/$i.jpg'),
            title: 'Picture $i',
            site: 'site$i.test',
            page: null,
          ),
      ],
    );
    await pumpLexomasticon(
      tester,
      size: kCompactWindow,
      config: config,
      imageKey: 'k',
      imageSearch: (_) => search,
    );
    await _openDeception(tester);
    await _tapImages(tester);
    final tiles = find.descendant(
      of: find.byKey(UiKeys.imagesGrid),
      matching: find.byType(AspectRatio),
    );
    expect(tiles, findsWidgets);
    for (final e in tiles.evaluate()) {
      expect(
        tester.getSize(find.byWidget(e.widget)).width,
        greaterThanOrEqualTo(config.sizes.minTapTarget),
      );
    }
  });
}
