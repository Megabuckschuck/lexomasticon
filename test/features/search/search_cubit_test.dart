import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/features/search/search_cubit.dart';

void main() {
  late SearchCubit cubit;

  setUp(() {
    cubit = SearchCubit();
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

  test('whitespace-only submit stays idle', () {
    cubit
      ..changed('   ')
      ..submit();
    expect(cubit.state.status, SearchStatus.idle);
  });

  test('submitting a word marks the feature as pending', () {
    cubit
      ..changed('epicheirema ')
      ..submit();
    expect(
      cubit.state,
      const SearchState(
        query: 'epicheirema ',
        status: SearchStatus.pendingFeature,
      ),
    );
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
