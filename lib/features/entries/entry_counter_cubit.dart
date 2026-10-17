import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/features/entries/entry_count_repository.dart';

@immutable
class EntryCounterState {
  const EntryCounterState({required this.isLoading, this.count});

  final bool isLoading;

  /// Null while loading, when unknown, or when the repository failed.
  final int? count;

  @override
  bool operator ==(Object other) =>
      other is EntryCounterState &&
      other.isLoading == isLoading &&
      other.count == count;

  @override
  int get hashCode => Object.hash(isLoading, count);
}

class EntryCounterCubit extends Cubit<EntryCounterState> {
  EntryCounterCubit(this._repository)
    : super(const EntryCounterState(isLoading: true));

  final EntryCountRepository _repository;

  /// Loads the count once. A failing repository yields `count == null`
  /// instead of an error, so the counter shows its placeholder.
  Future<void> load() async {
    final int? count = await _countOrNull();
    if (isClosed) {
      return;
    }
    emit(EntryCounterState(isLoading: false, count: count));
  }

  Future<int?> _countOrNull() async {
    try {
      return await _repository.countEntries();
    } catch (error) {
      debugPrint('EntryCounterCubit: count failed: $error');
      return null;
    }
  }
}
