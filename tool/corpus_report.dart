// Prints what the engine reads from each bundled entry, for reviewing the
// corpus with the client:
//
//   dart run tool/corpus_report.dart

import 'dart:io';

import 'package:lexomasticon/features/corpus/domain/corpus_index.dart';

import 'sync_corpus.dart';

void main() {
  final List<File> files =
      Directory(corpusDir)
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.md'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  final CorpusIndex index = buildCorpusIndex(<CorpusFile>[
    for (final f in files) (name: f.path, source: f.readAsStringSync()),
  ]);

  stdout.writeln(
    'id | title | type | proper noun | definition | related | warnings',
  );
  for (final e in index.entries) {
    stdout.writeln(
      '${e.id} | ${e.title} | ${e.type} | ${e.isProperNoun ? 'yes' : 'no'} | '
      '${e.definition == null ? 'n' : 'y'} | ${e.related.length} | '
      '${e.warnings.isEmpty ? '-' : e.warnings.join(', ')}',
    );
  }
  stdout.writeln('\nEntries: ${index.entryCount}');

  final Map<String, int> unresolved = <String, int>{};
  for (final e in index.entries) {
    for (final s in e.sections) {
      for (final link in s.allLinks) {
        if (index.lookup(link.target) == null) {
          unresolved.update(link.target, (n) => n + 1, ifAbsent: () => 1);
        }
      }
    }
  }
  final List<MapEntry<String, int>> sorted = unresolved.entries.toList()
    ..sort((a, b) {
      final int byCount = b.value.compareTo(a.value);
      return byCount != 0 ? byCount : a.key.compareTo(b.key);
    });
  stdout.writeln(
    '\nLink targets with no entry yet (${sorted.length}): '
    '${sorted.map((kv) => '${kv.key} (${kv.value})').join(', ')}',
  );

  final CorpusPlan plan = planCorpus(Directory.current);
  if (plan.nearMisses.isNotEmpty) {
    stdout.writeln(
      '\nLoaded, but please rename to .md: ${plan.nearMisses.join(', ')}',
    );
  }
}
