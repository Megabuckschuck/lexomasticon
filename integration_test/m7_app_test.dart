// Poetry Corner in the running app on the iPad simulator, driven like a
// user: type "Poetry Corner", fill the theme, choose Haiku, Write. When the
// simulator (this Mac) has Apple Intelligence, a real on-device poem and
// both boxes must appear; otherwise the "not available" note must show.
// flutter test integration_test/m7_app_test.dart -d "iPad Pro 11-inch (M5)"

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lexomasticon/app/bootstrap.dart';
import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/features/poetry/poem_writer.dart';
import 'package:lexomasticon/features/poetry/poetry_cubit.dart';

/// Real time passes (the model writes), so pump until [done] or time out.
Future<void> _waitFor(
  WidgetTester tester,
  bool Function() done, {
  int seconds = 15,
}) async {
  for (int i = 0; i < seconds * 10 && !done(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await tester.pump();
  }
  expect(done(), isTrue);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Poetry Corner in the running app', (tester) async {
    await bootstrap();
    await _waitFor(
      tester,
      () => find.byKey(UiKeys.title).evaluate().isNotEmpty,
    );
    await tester.enterText(find.byKey(UiKeys.searchField), 'Poetry Corner');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await _waitFor(
      tester,
      () => find.byKey(UiKeys.poetryPage).evaluate().isNotEmpty,
    );
    final PoetryCubit cubit = tester
        .element(find.byKey(UiKeys.poetryPage))
        .read<PoetryCubit>();
    await _waitFor(tester, () => cubit.state.availability != null);
    // ignore: avoid_print, the report says which path this machine took.
    print('M7 availability: ${cubit.state.availability}');

    await tester.enterText(find.byKey(UiKeys.poetryThemeField), 'the tide');
    await tester.tap(find.byKey(UiKeys.poetryStyle));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Haiku').last);
    await tester.pumpAndSettle();

    if (cubit.state.availability != PoemAvailability.available) {
      expect(find.byKey(UiKeys.poetryUnavailable), findsOneWidget);
      return;
    }
    await tester.ensureVisible(find.byKey(UiKeys.poetryWrite));
    await tester.tap(find.byKey(UiKeys.poetryWrite));
    await _waitFor(
      tester,
      () =>
          cubit.state.status == PoetryStatus.done ||
          cubit.state.status == PoetryStatus.error,
      seconds: 120,
    );
    // ignore: avoid_print, the real poem, for the report.
    print('M7 poem:\n${cubit.state.result?.poem}\nerror: ${cubit.state.error}');
    expect(cubit.state.status, PoetryStatus.done);
    await _waitFor(
      tester,
      () => cubit.state.result?.note != null || cubit.state.result!.noteFailed,
      seconds: 60,
    );
    // ignore: avoid_print, the real note, for the report.
    print('M7 note: ${cubit.state.result?.note}');
    expect(find.byKey(UiKeys.poetryPoem), findsOneWidget);
    expect(find.byKey(UiKeys.poetryShapeBox), findsOneWidget);
    await tester.ensureVisible(find.byKey(UiKeys.poetryNoteBox));
    await tester.pumpAndSettle();
    // Hold the screen so the screenshot shows the poem and both boxes.
    await Future<void>.delayed(const Duration(seconds: 6));
  });
}
