// Runs on the iPad simulator: flutter test integration_test -d "iPad Pro 11-inch (M5)"
// The Files picker itself is native UI, so the pick step is replaced; the
// rest (Documents folder, bundled library, Brave over the network) is real.
import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lexomasticon/features/corpus/corpus_cubit.dart';
import 'package:lexomasticon/features/corpus/corpus_importer.dart';
import 'package:lexomasticon/features/corpus/corpus_repository.dart';
import 'package:lexomasticon/features/corpus/domain/corpus_import.dart';
import 'package:lexomasticon/features/corpus/imported_corpus_store.dart';
import 'package:lexomasticon/features/extras/extra_pages.dart';
import 'package:lexomasticon/features/extras/web_extra_view.dart';
import 'package:lexomasticon/features/images/built_in_image_key.dart';
import 'package:lexomasticon/features/images/image_search.dart';
import 'package:lexomasticon/features/poetry/data/apple_poem_writer.dart';
import 'package:path_provider/path_provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('imported words join the bundled library and survive restart', (
    tester,
  ) async {
    final store = ImportedCorpusStore();
    CorpusCubit fresh() =>
        CorpusCubit(AssetCorpusRepository(imported: store.load));
    final corpus = fresh();
    await corpus.load();
    final int before = (await corpus.ready)!.entryCount;
    expect(before, greaterThan(50));

    final plan = await CorpusImporter(
      corpus: corpus,
      store: store,
      pick: () async => <PickedFile>[
        (
          name: 'batch.md',
          source:
              '## zzimportone\n### definitions\n1. First test word.\n\n'
              '## zzimporttwo\n### definitions\n1. Second test word.\n',
        ),
      ],
    ).run();
    expect(plan!.writes.keys, <String>['zzimportone', 'zzimporttwo']);
    expect((await corpus.ready)!.entryCount, before + 2);

    final restarted = fresh();
    await restarted.load();
    expect((await restarted.ready)!.lookup('zzimporttwo'), isNotNull);

    // Leave the simulator's library as it was.
    final String dir =
        '${(await getApplicationDocumentsDirectory()).path}/'
        '${ImportedCorpusStore.folder}';
    for (final id in plan.writes.keys) {
      File('$dir/$id.md').deleteSync();
    }
  });

  testWidgets('Extras: Sudoku Start opens the board and its stats are kept', (
    tester,
  ) async {
    const String asset = '${extrasAssetDir}lexomasticon-sudoku-app-9.html';
    final String html = await rootBundle.loadString(asset);

    // Opens the page the way the app does and returns a fresh controller.
    Future<WebViewController> open() async {
      final Completer<void> loaded = Completer<void>();
      final WebViewController c = WebViewController();
      await c.setJavaScriptMode(JavaScriptMode.unrestricted);
      await c.setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (!loaded.isCompleted) loaded.complete();
          },
        ),
      );
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: WebViewWidget(key: UniqueKey(), controller: c),
        ),
      );
      await loadExtra(c, asset, html);
      await loaded.future.timeout(const Duration(seconds: 20));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(seconds: 1)),
      );
      return c;
    }

    Future<String> js(WebViewController c, String code) async =>
        (await c.runJavaScriptReturningResult('String($code)')).toString();

    final WebViewController first = await open();
    final num before = num.parse(
      await js(first, 'Object.keys(localStorage).length'),
    );
    await first.runJavaScript("document.getElementById('startBtn').click()");
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 2)),
    );
    // The veil lifts and the clock runs: Start got past saving its stats.
    expect(
      await js(
        first,
        "document.getElementById('boardVeil').classList.contains('show')",
      ),
      'false',
    );
    expect(
      await js(first, "document.getElementById('timerDisplay').textContent"),
      isNot('00:00'),
    );

    // Reopened, the page still finds what it saved.
    final WebViewController again = await open();
    expect(
      num.parse(await js(again, 'Object.keys(localStorage).length')),
      greaterThanOrEqualTo(before > 0 ? before : 1),
    );
  });

  testWidgets('Poetry Corner details come from the real Swift side', (
    tester,
  ) async {
    final String? line = await const AppleOnDevicePoemWriter().details();
    expect(
      line,
      matches(RegExp(r'^Apple status: \S.* · iPadOS \d+(\.\d+)* · \S+')),
    );
  });

  testWidgets('Brave answers over the network (a bad key is refused)', (
    tester,
  ) async {
    await expectLater(
      BraveImageSearch('invalid-key').search('zebra', count: 5),
      throwsA(isA<HttpException>()),
    );
  });

  // Uses the key the build bundled from .env; skips itself without one.
  testWidgets(
    'with the real key Brave returns 5 https pictures with their site',
    (tester) async {
      final String key = await loadBuiltInImageKey(rootBundle);
      if (key.isEmpty) {
        markTestSkipped('no BRAVE_KEY in .env');
        return;
      }
      final images = await BraveImageSearch(key).search('zebra', count: 5);
      expect(images, hasLength(5));
      expect(images.every((i) => i.thumbnail.scheme == 'https'), isTrue);
      // Every picture says where it comes from.
      expect(images.every((i) => i.site.isNotEmpty), isTrue);
    },
  );
}
