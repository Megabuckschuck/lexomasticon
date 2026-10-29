import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexomasticon/features/corpus/corpus_cubit.dart';
import 'package:lexomasticon/features/corpus/corpus_repository.dart';
import 'package:lexomasticon/features/corpus/domain/corpus_index.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/entries/entry_count_repository.dart';

Entry _e(String id, [String? title]) =>
    Entry(id: id, title: title ?? id, type: 'lexical_seed');

class _Repo implements CorpusRepository {
  _Repo(this.result);

  final Future<CorpusIndex> Function() result;

  @override
  Future<CorpusIndex> load() => result();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final index = CorpusIndex(<Entry>[
    _e('bidiurnal-seismic-pulse'),
    _e('arfarfan-arc', "arfarfan'arf"),
    _e('epicheirema'),
    _e('epigram'),
    _e('epic'),
  ]);

  test('find forgives edge punctuation and a plural ending', () {
    expect(index.find('epigram.')?.id, 'epigram');
    expect(index.find('"Epic?"')?.id, 'epic');
    expect(index.find('epigrams')?.id, 'epigram');
    expect(index.find('epics!')?.id, 'epic');
    expect(index.find('epicheiremas')?.id, 'epicheirema');
    expect(index.find('epi'), isNull);
    expect(index.find('...'), isNull);
    expect(index.lookup('epigrams'), isNull);
  });

  test('lookup ignores case and treats spaces and hyphens alike', () {
    expect(index.lookup('Seismic Pulse'), isNull);
    expect(
      index.lookup('bidiurnal seismic pulse')?.id,
      'bidiurnal-seismic-pulse',
    );
    expect(index.lookup('  EPICHEIREMA ')?.id, 'epicheirema');
  });

  test('an apostrophe title resolves by title and by id', () {
    expect(index.lookup("arfarfan'arf")?.id, 'arfarfan-arc');
    expect(index.lookup('Arfarfan’Arf')?.id, 'arfarfan-arc');
    expect(index.lookup('arfarfan-arc')?.id, 'arfarfan-arc');
  });

  test('a duplicate key warns and the first id wins', () {
    final dup = CorpusIndex(<Entry>[_e('zeta', 'alpha'), _e('alpha')]);
    expect(dup.lookup('alpha')?.id, 'alpha');
    expect(dup.lookup('zeta')?.id, 'zeta');
    final zeta = dup.entries.firstWhere((e) => e.id == 'zeta');
    expect(zeta.warnings.single.kind, ParseWarningKind.duplicateKey);
    expect(dup.lookup('zeta'), same(zeta));
    expect(dup.entryCount, 2);
  });

  test('suggest keeps alphabetical order, the limit and one row per entry', () {
    expect(index.suggest('epi', 5).map((e) => e.id), <String>[
      'epic',
      'epicheirema',
      'epigram',
    ]);
    expect(index.suggest('epi', 2), hasLength(2));
    expect(index.suggest('', 5), isEmpty);
    expect(index.suggest('arf', 5).single.id, 'arfarfan-arc');
  });

  test('entryCount counts entries, not keys', () {
    expect(index.entryCount, 5);
  });

  test('CorpusCubit: ready, failed, and the corpus-backed count', () async {
    final ok = CorpusCubit(_Repo(() async => index));
    await ok.load();
    expect(ok.state, isA<CorpusReady>());
    expect(await CorpusEntryCountRepository(ok).countEntries(), 5);

    final bad = CorpusCubit(_Repo(() async => throw StateError('no list')));
    await bad.load();
    expect(bad.state, isA<CorpusFailed>());
    expect(await bad.ready, isNull);
    expect(await CorpusEntryCountRepository(bad).countEntries(), isNull);
  });

  test('AssetCorpusRepository loads every bundled entry', () async {
    final loaded = await AssetCorpusRepository().load();
    final files = Directory('assets/corpus').listSync().whereType<File>();
    expect(loaded.entryCount, files.length);
    expect(loaded.lookup('epicheirema')?.partOfSpeech, 'noun');
  });
}
