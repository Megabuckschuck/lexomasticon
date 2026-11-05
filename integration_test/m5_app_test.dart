// The whole app on the iPad simulator, driven like a user: search → See
// Images. With the key in .env (bundled by the build),
// 5 real pictures must load; without it the "add a key" notice must show.
// flutter test integration_test/m5_app_test.dart -d "iPad Pro 11-inch (M5)"

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lexomasticon/app/bootstrap.dart';
import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/features/images/built_in_image_key.dart';

/// Real time passes (network, isolate), so pump until [done] or time out.
Future<void> _waitFor(WidgetTester tester, bool Function() done) async {
  for (int i = 0; i < 150 && !done(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await tester.pump();
  }
  expect(done(), isTrue);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('See Images in the running app', (tester) async {
    final String builtIn = await loadBuiltInImageKey(rootBundle);
    await bootstrap();
    await _waitFor(
      tester,
      () => find.byKey(UiKeys.title).evaluate().isNotEmpty,
    );

    await tester.enterText(find.byKey(UiKeys.searchField), 'deception');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await _waitFor(
      tester,
      () => find.byKey(UiKeys.imagesButton).evaluate().isNotEmpty,
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(UiKeys.imagesButton));
    await tester.tap(find.byKey(UiKeys.imagesButton));

    if (builtIn.isEmpty) {
      await tester.pumpAndSettle();
      expect(find.byKey(UiKeys.imagesNotice), findsOneWidget);
    } else {
      await _waitFor(
        tester,
        () =>
            find.byKey(UiKeys.imagesGrid).evaluate().isNotEmpty ||
            find.byKey(UiKeys.imagesNotice).evaluate().isNotEmpty,
      );
      expect(find.byKey(UiKeys.imagesNotice), findsNothing);
      expect(find.byType(Image), findsNWidgets(5));
      // Let the pictures download before the screenshot.
      await Future<void>.delayed(const Duration(seconds: 4));
      await tester.pump();
    }
    await tester.ensureVisible(find.byKey(UiKeys.imagesButton));
    await tester.pump();
    debugPrint('M5_SCREENSHOT_NOW');
    await Future<void>.delayed(const Duration(seconds: 8));
  });
}
