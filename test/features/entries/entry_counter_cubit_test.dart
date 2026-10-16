import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/features/entries/entry_count_repository.dart';
import 'package:lexomasticon/features/entries/entry_counter_cubit.dart';

import '../../helpers/pump_app.dart';

class _ThrowingRepository implements EntryCountRepository {
  const _ThrowingRepository();

  @override
  Future<int?> countEntries() async => throw StateError('corpus unavailable');
}

void main() {
  test('starts loading with no count', () async {
    final cubit = EntryCounterCubit(const PlaceholderEntryCountRepository());
    expect(cubit.state, const EntryCounterState(isLoading: true));
    await cubit.close();
  });

  test('a repository returning 42 yields 42', () async {
    final cubit = EntryCounterCubit(const FixedEntryCountRepository(42));
    await cubit.load();
    expect(cubit.state, const EntryCounterState(isLoading: false, count: 42));
    await cubit.close();
  });

  test('the placeholder repository yields null', () async {
    final cubit = EntryCounterCubit(const PlaceholderEntryCountRepository());
    await cubit.load();
    expect(cubit.state, const EntryCounterState(isLoading: false));
    await cubit.close();
  });

  test('a throwing repository yields null without crashing', () async {
    final cubit = EntryCounterCubit(const _ThrowingRepository());
    await cubit.load();
    expect(cubit.state, const EntryCounterState(isLoading: false));
    await cubit.close();
  });
}
