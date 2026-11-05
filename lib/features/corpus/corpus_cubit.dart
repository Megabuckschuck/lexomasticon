import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexomasticon/features/corpus/corpus_repository.dart';
import 'package:lexomasticon/features/corpus/domain/corpus_index.dart';

sealed class CorpusState {
  const CorpusState();
}

final class CorpusLoading extends CorpusState {
  const CorpusLoading();
}

final class CorpusReady extends CorpusState {
  const CorpusReady(this.index);

  final CorpusIndex index;
}

/// The asset list couldn't be read. Individual bad files never get here.
final class CorpusFailed extends CorpusState {
  const CorpusFailed(this.message);

  final String message;
}

/// Loads the word library once, off the first frame.
class CorpusCubit extends Cubit<CorpusState> {
  CorpusCubit(this._repository) : super(const CorpusLoading());

  final CorpusRepository _repository;
  final Completer<CorpusIndex?> _ready = Completer<CorpusIndex?>();
  Future<CorpusIndex?>? _latest;
  bool _started = false;

  /// Completes with the newest index, or null if loading failed.
  Future<CorpusIndex?> get ready => _latest ?? _ready.future;

  /// The index now, or null while loading or after a failure.
  CorpusIndex? get current => switch (state) {
    CorpusReady(:final index) => index,
    _ => null,
  };

  /// Reads the library again (after an import). On failure the old index
  /// stays and the error is rethrown.
  Future<void> reload() async {
    await load();
    final CorpusIndex index = await _repository.load();
    _latest = Future<CorpusIndex?>.value(index);
    if (!isClosed) {
      emit(CorpusReady(index));
    }
  }

  Future<void> load() async {
    if (_started) {
      await ready;
      return;
    }
    _started = true;
    CorpusIndex? index;
    try {
      index = await _repository.load();
      if (!isClosed) {
        emit(CorpusReady(index));
      }
    } catch (error) {
      debugPrint('CorpusCubit: library failed to load: $error');
      if (!isClosed) {
        emit(CorpusFailed('$error'));
      }
    }
    _ready.complete(index);
  }
}
