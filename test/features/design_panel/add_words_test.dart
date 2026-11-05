import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_panel_spec.dart';
import 'package:lexomasticon/features/corpus/corpus_importer.dart';
import 'package:lexomasticon/features/corpus/domain/corpus_import.dart';
import 'package:lexomasticon/features/corpus/imported_corpus_store.dart';

import '../../helpers/pump_app.dart';

class _MemoryStore implements ImportedCorpusStore {
  final Map<String, String> files = <String, String>{};

  @override
  Future<Map<String, String>> load() async => Map.of(files);

  @override
  Future<void> save(Map<String, String> sources) async => files.addAll(sources);
}

Future<void> _openPanelAt(WidgetTester tester, Key key) async {
  await tester.longPress(find.byKey(UiKeys.title));
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(
    find.byKey(key),
    200,
    scrollable: find
        .descendant(
          of: find.byKey(UiKeys.designPanel),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.ensureVisible(find.byKey(key));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Add words saves the good files and lists every file', (
    tester,
  ) async {
    final store = _MemoryStore();
    await pumpLexomasticon(
      tester,
      size: kIpadLandscape,
      importer: (corpus) => CorpusImporter(
        corpus: corpus,
        store: store,
        pick: () async => <PickedFile>[
          (
            name: 'zebra.md',
            source: '## zebra\n### definitions\n1. A striped horse.\n',
          ),
          (name: 'photo.png', source: 'x'),
        ],
      ),
    );
    await _openPanelAt(tester, UiKeys.addWords);
    await tester.tap(find.byKey(UiKeys.addWords));
    await tester.pumpAndSettle();

    expect(find.byKey(UiKeys.importReport), findsOneWidget);
    expect(
      find.text(DesignPanelChrome.reportSummary(1, 0, 0, 1)),
      findsOneWidget,
    );
    expect(
      find.text(
        DesignPanelChrome.reportLine('zebra', DesignPanelChrome.outcomeAdded),
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        DesignPanelChrome.reportLine(
          'photo.png',
          DesignPanelChrome.problemNotMarkdown,
        ),
      ),
      findsOneWidget,
    );
    expect(store.files.keys, <String>['zebra']);
  });

  testWidgets('without an importer there is no Words section', (tester) async {
    await pumpLexomasticon(tester, size: kIpadLandscape);
    await _openPanelAt(
      tester,
      UiKeys.designControl(const <String>['layout', 'imageCount']),
    );
    await tester.drag(find.byKey(UiKeys.designPanel), const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(find.byKey(UiKeys.addWords), findsNothing);
    expect(find.text(DesignPanelChrome.library), findsNothing);
  });
}
