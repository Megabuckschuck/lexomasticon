import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_defaults.dart';
import 'package:lexomasticon/features/extras/extra_pages.dart';
import 'package:lexomasticon/features/extras/presentation/extras_page.dart';
import 'package:lexomasticon/features/home/presentation/home_page.dart';

import '../../helpers/pump_app.dart';

const String _tennis = 'assets/extras/tennis-grand-slams-2000-2026.html';

void main() {
  group('extraTitle', () {
    test('uses the page title', () {
      expect(
        extraTitle('<head><TITLE> Cats &amp; Dogs </TITLE></head>', 'a.html'),
        'Cats & Dogs',
      );
    });

    test('falls back to the file name', () {
      expect(
        extraTitle('<p>no title</p>', 'assets/extras/my-tide-table.HTML'),
        'my tide table',
      );
      expect(extraTitle('<title> </title>', 'assets/extras/x.html'), 'x');
    });
  });

  group('page address', () {
    const String url = 'https://extras.lexomasticon.invalid/sudoku.html';

    test('each page gets its own address under the extras origin', () {
      expect(extraPageUrl('${extrasAssetDir}sudoku.html'), url);
    });

    test('only the page itself and its anchors may load', () {
      expect(staysOnPage(url, url), isTrue);
      expect(staysOnPage('$url#top', url), isTrue);
      expect(staysOnPage('about:blank', url), isTrue);
      expect(staysOnPage('${extrasOrigin}other.html', url), isFalse);
      expect(staysOnPage('https://example.com/', url), isFalse);
    });
  });

  group('offlineHtml', () {
    test('puts the no-network policy right after the doctype', () {
      const String rest =
          '<html><HEAD lang="en"><title>t</title></head></html>';
      final String out = offlineHtml('<!DOCTYPE html>$rest');
      expect(
        out,
        startsWith('<!DOCTYPE html><meta http-equiv="Content-Security-Policy"'),
      );
      expect(out, contains("default-src 'none'"));
      expect(out, endsWith(rest));
    });

    test('text pasted above the page is dropped', () {
      const String page = '<!DOCTYPE html><html><head></head></html>';
      for (final String pasted in <String>[
        'Here is <b>it</b>.\nhtml\n',
        'Save this <html> file, <head> and all.\n',
        '\n',
      ]) {
        expect(offlineHtml('$pasted$page'), offlineHtml(page));
      }
      // His pages that start at <html> or <head> keep that start.
      expect(offlineHtml('html\n<html><head>'), endsWith('<html><head>'));
      expect(offlineHtml('html\n<head>'), startsWith('<meta '));
    });

    test('text that stays above the page still comes after the policy', () {
      expect(
        offlineHtml('Save this <html> file: <!DOCTYPE html><html><head>'),
        startsWith('<meta http-equiv="Content-Security-Policy"'),
      );
    });

    test('a page without a head still gets it, in front', () {
      expect(
        offlineHtml('<p>x</p>'),
        allOf(startsWith('<meta '), endsWith('<p>x</p>')),
      );
    });

    test('adds the tap-outside closer right after the policy', () {
      final String out = offlineHtml('<html><head><title>t</title></head>');
      final int policy = out.indexOf('Content-Security-Policy');
      final int closer = out.indexOf(extraTapOutside);
      expect(policy, greaterThan(0));
      expect(closer, greaterThan(policy));
      expect(closer, lessThan(out.indexOf('<title>')));
      expect(extraTapOutside, contains('blur()'));
      expect(offlineHtml('<p>x</p>'), contains(extraTapOutside));
    });

    test('the policy allows nothing from the network', () {
      expect(extraContentPolicy, isNot(contains('http')));
      expect(extraContentPolicy, isNot(contains('*')));
      expect(extraContentPolicy, contains("form-action 'none'"));
    });
  });

  group('portalCards', () {
    // Shaped like his index.html (IMG_2249).
    const String portal = '''
<style>
  .portal-card { display: block; border-left: 4px solid #38bdf8; }
  .portal-card:hover { border-left: 4px solid #ffffff; }
</style>
<a class="portal-card" href="land-borders-matrix.html">
  <div class="card-title">🌍 Land &amp; Borders</div>
  <div class="card-desc">0–14 neighbours</div>
</a>
<a class="portal-card" style="border-left-color:#34d399;" href="tennis.html">
  <div class="card-title">🎾 Tennis</div>
</a>
<a href="https://example.com/x.html">plain link, no card title</a>
<a class="portal-card" href="my%20page.html#top">
  <div class="card-title"><b>Mine</b></div>
</a>''';

    test('reads title, line and colour in his order', () {
      final Map<String, PortalCard> cards = portalCards(portal);
      expect(cards.keys, <String>[
        'land-borders-matrix.html',
        'tennis.html',
        'my-page.html',
      ]);
      final PortalCard land = cards['land-borders-matrix.html']!;
      expect(land.title, '🌍 Land & Borders');
      expect(land.description, '0–14 neighbours');
      // No colour of its own: the .portal-card rule's edge, not :hover's.
      expect(land.accent, const Color(0xFF38BDF8));
      expect(cards['tennis.html']!.accent, const Color(0xFF34D399));
      expect(cards['tennis.html']!.description, isNull);
      expect(cards['my-page.html']!.title, 'Mine');
    });

    test('no cards, no colour rule: nothing', () {
      expect(portalCards('<p>hello</p>'), isEmpty);
      expect(
        portalCards(
          '<a href="a.html"><div class="card-title">A</div></a>',
        )['a.html']!.accent,
        isNull,
      );
    });
  });

  test('isExtraPage: a whole page, not a pasted piece of code', () {
    expect(isExtraPage('<!DOCTYPE html><html></html>'), isTrue);
    expect(isExtraPage('<HTML lang="en"><body></body></HTML>'), isTrue);
    expect(isExtraPage('javascript\n\n```\n  { name: "Lithuania" },'), isFalse);
  });

  test('his pages are listed in his menu order with his cards', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final List<ExtraPage> pages = await loadExtraPages(rootBundle);
    final List<String> assets = pages.map((p) => p.asset).toList();
    expect(assets, contains(_tennis));
    // His menu page and the pasted code piece are not pages.
    expect(assets, isNot(contains(extrasPortalAsset)));
    expect(assets, isNot(contains('assets/extras/flags-matrix-part-2.html')));
    expect(assets.first, 'assets/extras/land-borders-matrix.html');
    final ExtraPage tennis = pages.firstWhere((p) => p.asset == _tennis);
    expect(tennis.title, contains('Grand Slam Tennis'));
    expect(tennis.description, isNotNull);
    expect(tennis.accent, const Color(0xFF34D399));
  });

  for (final size in <Size>[kIpadPortrait, kIpadLandscape]) {
    testWidgets('Home → Extras → tennis page → X back Home ($size)', (
      tester,
    ) async {
      await pumpLexomasticon(tester, size: size);
      expect(find.byKey(UiKeys.poetryButton), findsOneWidget);
      await tester.tap(find.byKey(UiKeys.extrasButton));
      await tester.pumpAndSettle();
      expect(find.byType(ExtrasPage), findsOneWidget);
      // No trail arrows or Recent History on a side page.
      expect(find.byKey(UiKeys.recentWordsButton), findsNothing);
      // Reading the bundle is real I/O.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pumpAndSettle();
      // Each page is a card with his one-line description.
      final ExtraPage tennis = (await tester.runAsync(
        () => loadExtraPages(rootBundle),
      ))!.firstWhere((p) => p.asset == _tennis);
      expect(find.text(tennis.description!), findsOneWidget);
      await tester.ensureVisible(find.byKey(UiKeys.extraItem(_tennis)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(UiKeys.extraItem(_tennis)));
      await tester.pumpAndSettle();
      expect(find.byKey(UiKeys.extraView), findsOneWidget);
      expect(find.text(_tennis), findsOneWidget);
      await tester.tap(find.byKey(UiKeys.sideExit));
      await tester.pumpAndSettle();
      expect(find.byType(HomePage), findsOneWidget);
      expect(find.byType(ExtrasPage), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the card edge follows the edge thickness setting', (
    tester,
  ) async {
    const double edge = 9;
    await pumpLexomasticon(
      tester,
      size: kIpadPortrait,
      config: kDefaultDesignConfig.copyWith(
        sizes: kDefaultDesignConfig.sizes.copyWith(extrasCardEdgeWidth: edge),
      ),
    );
    await tester.tap(find.byKey(UiKeys.extrasButton));
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    final Container card = tester.widget<Container>(
      find
          .descendant(
            of: find.byKey(UiKeys.extraItem(_tennis)),
            matching: find.byType(Container),
          )
          .first,
    );
    final BoxDecoration box = card.decoration! as BoxDecoration;
    expect((box.border! as Border).left.width, edge);
    expect((box.border! as Border).left.color, const Color(0xFF34D399));
  });
}
