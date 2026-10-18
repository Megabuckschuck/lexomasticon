import 'package:lexomasticon/features/corpus/corpus_cubit.dart';

/// Source of the library's total entry count.
abstract interface class EntryCountRepository {
  /// The total number of entries, or null when it is not known.
  Future<int?> countEntries();
}

/// Always null ("not known"). Kept for tests and as a safe fallback.
class PlaceholderEntryCountRepository implements EntryCountRepository {
  const PlaceholderEntryCountRepository();

  @override
  Future<int?> countEntries() async => null;
}

/// The number of distinct entries in the loaded library; waits for it.
class CorpusEntryCountRepository implements EntryCountRepository {
  const CorpusEntryCountRepository(this._corpus);

  final CorpusCubit _corpus;

  @override
  Future<int?> countEntries() async => (await _corpus.ready)?.entryCount;
}
