import 'package:lexomasticon/core/markdown/entry_parser.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/corpus/domain/word_search.dart';

typedef CorpusFile = ({String name, String source});

/// Parses and indexes [files]. Pure Dart, so it can run in an isolate.
CorpusIndex buildCorpusIndex(List<CorpusFile> files) =>
    CorpusIndex(files.map((f) => parseEntry(f.source, fileName: f.name)));

/// Lowercase, trimmed, apostrophes removed, and runs of spaces, `_` and `-`
/// turned into one `-`: `Arfarfan'Arf` → `arfarfanarf`,
/// `bidiurnal seismic pulse` → `bidiurnal-seismic-pulse`.
String normalizeKey(String s) => s
    .trim()
    .toLowerCase()
    .replaceAll(RegExp('[\'’]'), '')
    .replaceAll(RegExp(r'[\s_-]+'), '-');

/// The word index. Pure Dart. Each entry is found by its title and by its id.
class CorpusIndex {
  /// On a key collision the entry with the first id (sorted) wins; the others
  /// get a `duplicateKey` warning and stay reachable by their own id.
  factory CorpusIndex(Iterable<Entry> entries) {
    final List<Entry> sorted = entries.toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    final Map<String, Entry> byKey = <String, Entry>{};
    final List<Entry> indexed = <Entry>[];
    for (Entry entry in sorted) {
      for (final String key in <String>{
        normalizeKey(entry.id),
        normalizeKey(entry.title),
      }) {
        final Entry? owner = byKey[key];
        if (owner == null) {
          byKey[key] = entry;
        } else {
          entry = entry.withWarning(
            ParseWarning(ParseWarningKind.duplicateKey, '$key → ${owner.id}'),
          );
        }
      }
      indexed.add(entry);
    }
    // Re-point keys at the copies that carry the warnings.
    final Map<String, Entry> byId = <String, Entry>{
      for (final e in indexed) e.id: e,
    };
    final Map<String, Entry> found = <String, Entry>{
      for (final kv in byKey.entries) kv.key: byId[kv.value.id]!,
    };
    return CorpusIndex._(
      List<Entry>.unmodifiable(indexed),
      found,
      byKey.keys.toList()..sort(),
      // Each title once: the entry a typed search would open.
      WordSearch(<Entry>{
        for (final Entry e in indexed) found[normalizeKey(e.title)]!,
      }),
    );
  }

  CorpusIndex._(this.entries, this._byKey, this._keys, this.words);

  /// Search-as-you-type (M8).
  final WordSearch words;

  /// Every entry, sorted by id.
  final List<Entry> entries;
  final Map<String, Entry> _byKey;
  final List<String> _keys;

  /// Distinct entries (not keys).
  int get entryCount => entries.length;

  /// Exact match after [normalizeKey].
  Entry? lookup(String query) => _byKey[normalizeKey(query)];

  /// A typed search: [lookup], then without edge punctuation
  /// (`deception.`), then without a plural `s`/`es` (`aspersions`).
  Entry? find(String query) {
    final String bare = query.trim().replaceAll(_edgePunctuation, '');
    return lookup(query) ??
        lookup(bare) ??
        (bare.endsWith('s')
            ? lookup(bare.substring(0, bare.length - 1)) ??
                  (bare.endsWith('es')
                      ? lookup(bare.substring(0, bare.length - 2))
                      : null)
            : null);
  }

  static final RegExp _edgePunctuation = RegExp(
    r'^[^\p{L}\p{N}]+|[^\p{L}\p{N}]+$',
    unicode: true,
  );

  /// Entries with a key starting with [query], alphabetical by key, each
  /// entry once, at most [limit].
  List<Entry> suggest(String query, int limit) {
    final String q = normalizeKey(query);
    if (q.isEmpty || limit <= 0) {
      return const <Entry>[];
    }
    final Set<Entry> found = <Entry>{};
    for (final String key in _keys) {
      if (key.startsWith(q)) {
        found.add(_byKey[key]!);
        if (found.length == limit) {
          break;
        }
      }
    }
    return found.toList(growable: false);
  }
}
