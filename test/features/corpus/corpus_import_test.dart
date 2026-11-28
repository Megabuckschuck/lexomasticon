import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexomasticon/features/corpus/corpus_cubit.dart';
import 'package:lexomasticon/features/corpus/corpus_importer.dart';
import 'package:lexomasticon/features/corpus/corpus_repository.dart';
import 'package:lexomasticon/features/corpus/domain/corpus_import.dart';
import 'package:lexomasticon/features/corpus/imported_corpus_store.dart';

String _entry(String word, {String definition = 'A test meaning.'}) =>
    '## $word\n\n### etymology\nFrom test.\n\n### definitions\n'
    '1. Elementary Definition: $definition\n';

/// Serves `assets/corpus/` files from memory.
class _Bundle extends CachingAssetBundle {
  _Bundle(this.files);

  final Map<String, String> files;

  @override
  Future<ByteData> load(String key) async {
    if (key == 'AssetManifest.bin') {
      return const StandardMessageCodec().encodeMessage(<String, Object?>{
        for (final k in files.keys) k: <Object?>[],
      })!;
    }
    final String? text = files[key];
    if (text == null) {
      throw StateError('missing $key');
    }
    return ByteData.sublistView(utf8.encode(text));
  }
}

void main() {
  group('splitBulkFile', () {
    test('one entry stays whole', () {
      expect(splitBulkFile(_entry('alpha')), hasLength(1));
    });

    test('entries without front matter split at the title heading', () {
      final parts = splitBulkFile(
        'markdown\n${_entry('alpha')}\n${_entry('beta')}\n${_entry('gamma')}',
      );
      expect(parts, hasLength(3));
      expect(parts[0], startsWith('markdown\n## alpha'));
      expect(parts[2], startsWith('## gamma'));
    });

    test('a word list with grouped headings stays whole', () {
      const String list =
          '## 1. Group one\n### apperception\ntext\n'
          '## 2. Group two\n### quiddity\ntext\n';
      expect(splitBulkFile(list), <String>[list]);
    });

    test('an intro word list above the entries is dropped', () {
      // Client's 80+ upload (27 Nov): a grouped word list (### headings)
      // above the ## entries kept the whole file as one item.
      const String intro =
          '```\n### 1. People\n* **Acarologist:** studies mites.\n'
          '### 2. Phobias\n* **Hodophobia:** fear of travel.\n\n---\n';
      final List<String> parts = splitBulkFile(
        '$intro${_entry('alpha')}\n${_entry('beta')}',
      );
      expect(parts, hasLength(2));
      expect(parts[0], startsWith('## alpha'));
      expect(parts.join(), isNot(contains('Phobias')));
    });

    test('the client\'s intro word list is dropped, both entries kept', () {
      final List<String> parts = splitBulkFile(
        File('test/fixtures/corpus/intro-word-list-bulk.md').readAsStringSync(),
      );
      expect(parts, hasLength(2));
      expect(parts[0], startsWith('## scurryfunge'));
      expect(parts[1], startsWith('## respair'));
      expect(parts.join(), isNot(contains('Specialists, Collectors')));
    });

    test('a lead-in that is itself an entry is never dropped', () {
      // List-shaped lead-in (so only the entry check can keep it) above
      // entries with bold labels (so no ### level splits first).
      String bold(String w) => '## $w\n**Etymology**\nFrom test.\n';
      final String bulk =
          '### zeta\n#### etymology\n- From test.\n${bold('alpha')}'
          '${bold('beta')}';
      expect(splitBulkFile(bulk), <String>[bulk]);
    });

    test('a headed intro with bulleted provenance keeps the file whole', () {
      final String bulk =
          '### Import notes\n- Source: OED\n- Licence: client supplied\n'
          '${_entry('alpha')}\n${_entry('beta')}';
      expect(splitBulkFile(bulk), <String>[bulk]);
    });

    test('a headed intro holding notes keeps the file whole', () {
      final String bulk =
          '### Import notes\nimportant provenance\n'
          '${_entry('alpha')}\n${_entry('beta')}';
      expect(splitBulkFile(bulk), <String>[bulk]);
    });

    test('entries opened by front matter with a type split there', () {
      const String bulk =
          '---\ntype: lexical_seed\ntitle: alpha\n---\nbody a\n---\n'
          '---\ntype: lexical_seed\ntitle: beta\n---\nbody b\n';
      expect(splitBulkFile(bulk), hasLength(2));
    });

    test('front matter wins when some entries lost their heading marks', () {
      // Client's W dump (19 Nov): pasted as rendered text, so some entries
      // have `wack` / `definitions` as plain lines instead of headings.
      String fm(String w) => '---\ntype: dictionary-seed\nword: $w\n---\n';
      final String bulk =
          '${fm('alpha')}${_entry('alpha')}\n'
          '${fm('beta')}beta\n\ndefinitions\n\n1. Plain meaning.\n\n'
          '${fm('gamma')}${_entry('gamma')}\n'
          '${fm('delta')}delta\n\netymology\n\nFrom test.\n';
      final List<String> parts = splitBulkFile(bulk);
      expect(parts, hasLength(4));
      expect(parts[1], contains('word: beta'));
      expect(parts[1], isNot(contains('gamma')));
      expect(parts[3], contains('word: delta'));
    });

    test('no bundled corpus file is split', () {
      for (final f in Directory('assets/corpus').listSync().whereType<File>()) {
        expect(
          splitBulkFile(f.readAsStringSync()),
          hasLength(1),
          reason: f.path,
        );
      }
    });
  });

  group('planImport', () {
    test('keeps nothing after the versioning block, per entry', () {
      const String versioning =
          '\n### versioning\n* **Lexomasticon Edition**: 1.4\n';
      final ImportPlan plan = planImport(
        <PickedFile>[
          (
            name: 'one.md',
            source: '${_entry('one')}$versioning\nWant another word?\n',
          ),
          (
            name: 'bulk.md',
            source:
                '${_entry('alpha')}$versioning\nShall I go on?\n\n'
                '${_entry('beta')}$versioning\nDone!\n',
          ),
        ],
        saved: const <String, String>{},
        existingIds: const <String>{},
      );
      expect(
        plan.writes.keys,
        unorderedEquals(<String>['one', 'alpha', 'beta']),
      );
      for (final String text in plan.writes.values) {
        expect(text.trimRight(), endsWith('**Lexomasticon Edition**: 1.4'));
      }
    });

    test('reports added, updated, unchanged and rejected files', () {
      final ImportPlan plan = planImport(
        <PickedFile>[
          (name: 'new.md', source: _entry('new')),
          (name: 'deception.md', source: _entry('deception')),
          (name: 'same.md', source: _entry('same')),
          (name: 'photo.png', source: 'x'),
          (name: 'notes.md', source: 'just some notes'),
          (name: 'broken.md', source: null),
        ],
        saved: <String, String>{'same': _entry('same')},
        existingIds: <String>{'deception', 'same'},
      );
      expect(
        plan.items.map((i) => (i.name, i.outcome, i.problem)).toList(),
        <Object>[
          ('new.md', ImportOutcome.added, null),
          ('deception.md', ImportOutcome.updated, null),
          ('same.md', ImportOutcome.unchanged, null),
          ('photo.png', ImportOutcome.rejected, ImportProblem.notMarkdown),
          ('notes.md', ImportOutcome.rejected, ImportProblem.notAnEntry),
          ('broken.md', ImportOutcome.rejected, ImportProblem.unreadable),
        ],
      );
      expect(plan.writes.keys, <String>['new', 'deception']);
    });

    test('a bulk file names each entry by its title', () {
      final ImportPlan plan = planImport(
        <PickedFile>[
          (name: 'batch.md', source: '${_entry('alpha')}\n${_entry('beta')}'),
        ],
        saved: const <String, String>{},
        existingIds: const <String>{},
      );
      expect(plan.writes.keys, <String>['alpha', 'beta']);
      expect(plan.count(ImportOutcome.added), 2);
    });
  });

  test('imported words are saved, replace bundled ones and survive a '
      'restart', () async {
    final Directory tmp = Directory.systemTemp.createTempSync('lexo_import');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final store = ImportedCorpusStore(baseDir: () async => tmp);
    final bundle = _Bundle(<String, String>{
      'assets/corpus/alpha.md': _entry('alpha', definition: 'Bundled.'),
    });
    CorpusCubit cubitFor() => CorpusCubit(
      AssetCorpusRepository(bundle: bundle, imported: store.load),
    );

    final CorpusCubit corpus = cubitFor();
    addTearDown(corpus.close);
    await corpus.load();
    final importer = CorpusImporter(
      corpus: corpus,
      store: store,
      pick: () async => <PickedFile>[
        (name: 'alpha.md', source: _entry('alpha', definition: 'Imported.')),
        (name: 'beta.md', source: _entry('beta')),
      ],
    );
    final ImportPlan? plan = await importer.run();
    expect(plan!.count(ImportOutcome.updated), 1);
    expect(plan.count(ImportOutcome.added), 1);

    final index = (await corpus.ready)!;
    expect(index.entryCount, 2);
    expect(index.lookup('beta'), isNotNull);
    expect(index.lookup('alpha')!.definition, contains('Imported.'));

    // A fresh start reads the saved files again.
    final CorpusCubit restarted = cubitFor();
    addTearDown(restarted.close);
    await restarted.load();
    expect((await restarted.ready)!.lookup('beta'), isNotNull);
  });
}
