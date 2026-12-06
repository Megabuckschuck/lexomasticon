import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/features/corpus/domain/corpus_index.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/search/launch_page.dart';
import 'package:lexomasticon/features/search/search_cubit.dart';

final CorpusIndex _index = CorpusIndex(<Entry>[
  const Entry(id: 'epicheirema', title: 'Epicheirema', type: 'lexical_seed'),
  const Entry(id: 'epigram', title: 'epigram', type: 'lexical_seed'),
]);

void main() {
  late SearchCubit cubit;
  late List<String> searched;

  setUp(() {
    searched = <String>[];
    cubit = SearchCubit(
      corpus: () => Future<CorpusIndex?>.value(_index),
      suggestionLimit: () => 5,
      onSearch: searched.add,
    );
  });

  tearDown(() async {
    await cubit.close();
  });

  test('starts empty and idle', () {
    expect(cubit.state, const SearchState());
  });

  test('changed stores the query and stays idle', () {
    cubit.changed('abc');
    expect(cubit.state, const SearchState(query: 'abc'));
  });

  test('whitespace-only submit stays idle and reports nothing', () async {
    cubit.changed('   ');
    await cubit.submit();
    expect(cubit.state.status, SearchStatus.idle);
    expect(searched, isEmpty);
  });

  test(
    'a known word is found, in any case, and reported by display title',
    () async {
      await cubit.search('EPICHEIREMA ');
      expect(cubit.state.status, SearchStatus.found);
      expect(cubit.state.entry?.id, 'epicheirema');
      expect(cubit.state.query, 'EPICHEIREMA ');
      expect(searched, <String>['epicheirema']);
    },
  );

  test(
    '"Poetry Corner" launches the page: no lookup, no report, bubble cleared',
    () async {
      await cubit.search('  poetry CORNER ');
      expect(cubit.state.status, SearchStatus.launch);
      expect(cubit.state.launch, LaunchPage.poetryCorner);
      expect(cubit.state.query, '');
      expect(searched, isEmpty);
    },
  );

  test('a miss suggests prefix matches and is not reported', () async {
    await cubit.search('epi');
    expect(cubit.state.status, SearchStatus.notFound);
    expect(cubit.state.suggestions.map((e) => e.id), <String>[
      'epicheirema',
      'epigram',
    ]);
    await cubit.search('xyz');
    expect(cubit.state.status, SearchStatus.notFound);
    expect(cubit.state.suggestions, isEmpty);
    expect(searched, isEmpty);
  });

  test('waits for the library, and typing meanwhile wins', () async {
    final corpus = Completer<CorpusIndex?>();
    final waiting = SearchCubit(
      corpus: () => corpus.future,
      onSearch: searched.add,
    );
    addTearDown(waiting.close);
    final pending = waiting.search('epigram');
    expect(waiting.state.status, SearchStatus.searching);
    final second = waiting.search('epicheirema');
    corpus.complete(_index);
    await Future.wait(<Future<void>>[pending, second]);
    expect(waiting.state.entry?.id, 'epicheirema');
    expect(searched, <String>['epicheirema']);
  });

  test('a failed library leaves the search idle', () async {
    final failed = SearchCubit(corpus: Future<CorpusIndex?>.value);
    addTearDown(failed.close);
    await failed.search('epigram');
    expect(failed.state, const SearchState(query: 'epigram'));
  });

  test('reset after unsubmitted typing emits an empty idle state', () async {
    final emitted = <SearchState>[];
    final subscription = cubit.stream.listen(emitted.add);
    cubit
      ..changed('abc')
      ..reset();
    await Future<void>.delayed(Duration.zero);
    await subscription.cancel();
    expect(emitted, const <SearchState>[
      SearchState(query: 'abc'),
      SearchState(),
    ]);
  });
}
