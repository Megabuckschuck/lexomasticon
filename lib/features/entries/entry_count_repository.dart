/// Source of the library's total entry count.
///
/// M1 ships [PlaceholderEntryCountRepository]; M2 replaces it with a
/// corpus-backed implementation.
abstract interface class EntryCountRepository {
  /// The total number of entries, or null when it is not known.
  Future<int?> countEntries();
}

/// Returns null ("not known yet") until M2 wires the real corpus count.
class PlaceholderEntryCountRepository implements EntryCountRepository {
  const PlaceholderEntryCountRepository();

  @override
  Future<int?> countEntries() async => null;
}
