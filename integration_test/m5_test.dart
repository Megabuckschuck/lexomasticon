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

// Opens a page the way the app does and returns a fresh controller.
Future<WebViewController> _openExtra(
  WidgetTester tester,
  String asset,
  String html,
) async {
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
  await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 1)));
  return c;
}

Future<String> _js(WebViewController c, String code) async =>
    (await c.runJavaScriptReturningResult('String($code)')).toString();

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

    final WebViewController first = await _openExtra(tester, asset, html);
    final num before = num.parse(
      await _js(first, 'Object.keys(localStorage).length'),
    );
    await first.runJavaScript("document.getElementById('startBtn').click()");
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 2)),
    );
    // The veil lifts and the clock runs: Start got past saving its stats.
    expect(
      await _js(
        first,
        "document.getElementById('boardVeil').classList.contains('show')",
      ),
      'false',
    );
    expect(
      await _js(first, "document.getElementById('timerDisplay').textContent"),
      isNot('00:00'),
    );

    // Reopened, the page still finds what it saved.
    final WebViewController again = await _openExtra(tester, asset, html);
    expect(
      num.parse(await _js(again, 'Object.keys(localStorage).length')),
      greaterThanOrEqualTo(before > 0 ? before : 1),
    );
  });

  testWidgets('Extras: the trawl page keeps its words between visits', (
    tester,
  ) async {
    const String asset = '${extrasAssetDir}corpus-trawl-workbench-app-16.html';
    final String html = await rootBundle.loadString(asset);
    Future<WebViewController> open() => _openExtra(tester, asset, html);
    const String words = "VAULT.map(v => v.word).join(',')";
    const String progress = "document.getElementById('progTxt').textContent";

    // Runs [code], then waits until the page has finished changing its vault.
    Future<void> act(WebViewController c, String code) async {
      await c.runJavaScript(code);
      for (int i = 0; i < 60; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 250)),
        );
        if (await _js(c, 'vaultBusy') == 'false') return;
      }
      fail('The page is still busy');
    }

    String import(String name, String text) =>
        '''
        (() => {
          const d = new DataTransfer();
          d.items.add(new File([$text], '$name'));
          const f = document.getElementById('filePick');
          f.files = d.files;
          f.dispatchEvent(new Event('change'));
        })();''';
    const String clear = "document.getElementById('clearCacheBtn').click();";
    const String trawl = "document.getElementById('trawlRepoBtn').click();";

    // GitHub, answered from [tree]: path to (sha, text). The app is offline.
    String github(String tree) =>
        '''
        window.downloads = 0;
        window.fetch = async u => {
          const t = $tree;
          if (u.includes('api.github.com')) return { ok: true, json: async () => ({ tree:
            Object.keys(t).map(p => ({ type: 'blob', path: p, sha: t[p][0] })) }) };
          window.downloads++;
          return { ok: true, text: async () => t[u.split('/').pop()][1] };
        };''';

    WebViewController c = await open();
    await act(c, clear);

    // Bigger than the 5 MB localStorage allows, and still there on reopening.
    await act(c, import('mine.md', "'## mine\\n' + 'x'.repeat(8000000)"));
    expect(await _js(c, progress), contains('cached offline'));
    c = await open();
    expect(await _js(c, words), 'mine');
    expect(
      await _js(c, 'VAULT[0].sections.__all__.length'),
      (8000000 + '## mine\n'.length).toString(),
    );

    // Words saved by the old version of the page move over.
    await c.runJavaScript(
      "localStorage.setItem(LEGACY_KEY, JSON.stringify([parseSeedMd('old.md', '## old')]))",
    );
    c = await open();
    expect(await _js(c, words), 'mine,old');
    expect(await _js(c, 'localStorage.getItem(LEGACY_KEY)'), 'null');

    // Only new and changed files are fetched; a renamed or removed word goes,
    // your own files stay.
    await act(
      c,
      github("{'a.md': ['1', '## aa'], 'b.md': ['1', '## bb']}") + trawl,
    );
    expect(await _js(c, words), 'aa,bb,mine,old');
    await act(
      c,
      github("{'a.md': ['2', '## az'], 'c.md': ['1', '## cc']}") + trawl,
    );
    expect(await _js(c, words), 'az,cc,mine,old');
    expect(await _js(c, 'window.downloads'), '2');
    await act(
      c,
      github("{'a.md': ['2', '## az'], 'c.md': ['1', '## cc']}") + trawl,
    );
    expect(await _js(c, 'window.downloads'), '0');

    // A failed save or clear is reported, never passed off as done.
    await act(
      c,
      'window.realStore = vaultStore;'
      'vaultStore = () => Promise.reject(new Error());$clear',
    );
    expect(await _js(c, progress), contains('could not be cleared'));
    expect(await _js(c, words), 'az,cc,mine,old');
    await act(c, import('two.md', "'## two'"));
    expect(await _js(c, progress), contains('could not be saved'));

    await act(c, 'vaultStore = window.realStore;$clear');
    c = await open();
    expect(await _js(c, 'VAULT.length'), '0');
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
