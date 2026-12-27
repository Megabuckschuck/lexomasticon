import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/features/corpus/domain/corpus_index.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/search/launch_page.dart';
import 'package:lexomasticon/features/search/search_cubit.dart';

import '../../helpers/pump_app.dart';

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
    unawaited(cubit.changed('abc'));
    expect(cubit.state, const SearchState(query: 'abc'));
  });

  test('whitespace-only submit stays idle and reports nothing', () async {
    await cubit.changed('   ');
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
    unawaited(cubit.changed('abc'));
    cubit.reset();
    await Future<void>.delayed(Duration.zero);
    await subscription.cancel();
    expect(emitted, const <SearchState>[
      SearchState(query: 'abc'),
      SearchState(),
    ]);
  });

  group('drop-down and autocorrect', () {
    late SearchCubit live;

    SearchCubit make(Future<CorpusIndex?> Function() corpus) => SearchCubit(
      corpus: corpus,
      suggestionLimit: () => 5,
      predict: () => (from: 4, count: 20, before: 3, meanings: 12),
      isEverydayWord: <String>{'planet'}.contains,
      onSearch: searched.add,
    );

    final CorpusIndex index = CorpusIndex(<Entry>[
      for (final String t in <String>[
        'epicheirema',
        'epigram',
        'planets',
        'bated',
        'colour',
        'colon',
      ])
        Entry(id: t, title: t, type: 'x'),
    ]);

    setUp(() => live = make(() async => index));
    tearDown(() => live.close());

    test('opens from the 4th letter, not before', () async {
      await live.changed('epi');
      expect(live.state.isPredicting, isFalse);
      await live.changed('epig');
      expect(live.state.status, SearchStatus.idle);
      expect(live.state.closestWords[live.state.closest].id, 'epigram');
    });

    test('a tapped word opens and is reported', () {
      live.open(index.lookup('epigram')!);
      expect(live.state.status, SearchStatus.found);
      expect(live.state.isPredicting, isFalse);
      expect(searched, <String>['epigram']);
    });

    test('one near miss opens silently', () async {
      await live.search('Epichirema');
      expect(live.state.status, SearchStatus.found);
      expect(live.state.entry?.id, 'epicheirema');
      expect(searched, <String>['epicheirema']);
    });

    test('several near misses are offered, not guessed', () async {
      await live.search('bate');
      expect(live.state.entry?.id, 'bated');
      final both = make(
        () async => CorpusIndex(<Entry>[
          for (final String t in <String>['acme', 'acne'])
            Entry(id: t, title: t, type: 'x'),
        ]),
      );
      addTearDown(both.close);
      await both.search('acbe');
      expect(both.state.status, SearchStatus.notFound);
      expect(both.state.suggestions.map((e) => e.id), <String>['acme', 'acne']);
    });

    test('a real English word is never swapped', () async {
      await live.search('planet');
      expect(live.state.status, SearchStatus.notFound);
      expect(live.state.suggestions.single.id, 'planets');
      expect(live.state.isPredicting, isTrue);
      expect(searched, isEmpty);
    });

    test('real words, forms included, never open another word', () async {
      final real = SearchCubit(
        corpus: () async => kTestCorpus,
        suggestionLimit: () => 5,
        predict: () => (from: 4, count: 20, before: 3, meanings: 12),
        isEverydayWord: kTestEverydayWords.containsForm,
        onSearch: searched.add,
      );
      addTearDown(real.close);
      for (final String word in <String>[
        'effects',
        'breaking',
        'baited',
        'subtext',
        'tore',
      ]) {
        await real.search(word);
        expect(real.state.status, SearchStatus.notFound, reason: word);
      }
      expect(real.state.suggestions.map((e) => e.id), contains('yore'));
      expect(searched, isEmpty);
      // The title without its accents is the word itself.
      await real.search('protege');
      expect(real.state.entry?.id, 'protégé');
      await real.search('Epichirema');
      expect(real.state.entry?.id, 'epicheirema');
    });

    test('punctuation does not lift the guard', () async {
      await live.search('planet.');
      expect(live.state.status, SearchStatus.notFound);
      await live.search('color!');
      expect(live.state.entry?.id, 'colour');
    });

    test('near misses are offered whatever the drop-down start is', () async {
      final late6 = SearchCubit(
        corpus: () async => CorpusIndex(<Entry>[
          for (final String t in <String>['acme', 'acne'])
            Entry(id: t, title: t, type: 'x'),
        ]),
        suggestionLimit: () => 5,
        predict: () => (from: 6, count: 20, before: 3, meanings: 12),
      );
      addTearDown(late6.close);
      await late6.search('acbe');
      expect(late6.state.suggestions.map((e) => e.id), <String>[
        'acme',
        'acne',
      ]);
    });

    test('an American spelling finds the British title', () async {
      await live.search('color');
      expect(live.state.entry?.id, 'colour');
    });

    test('"Colour search" launches the colour page', () async {
      await live.search('Colour search');
      expect(live.state.launch, LaunchPage.colourSearch);
    });

    test('later typing wins while the library loads', () async {
      final loading = Completer<CorpusIndex?>();
      final slow = make(() => loading.future);
      addTearDown(slow.close);
      final Future<void> first = slow.changed('epig');
      final Future<void> second = slow.changed('ep');
      loading.complete(index);
      await Future.wait(<Future<void>>[first, second]);
      expect(slow.state, const SearchState(query: 'ep'));
    });
  });
}
