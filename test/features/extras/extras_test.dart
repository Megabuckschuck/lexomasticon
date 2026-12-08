import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexomasticon/app/ui_keys.dart';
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

  test('his tennis page is bundled and listed by its title', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final List<ExtraPage> pages = await loadExtraPages(rootBundle);
    expect(pages.map((p) => p.asset), contains(_tennis));
    expect(
      pages.firstWhere((p) => p.asset == _tennis).title,
      'Grand Slam Tennis (2000 - 2026)',
    );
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
}
