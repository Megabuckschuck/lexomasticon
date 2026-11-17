// Copies the client's entry files from the repo root into assets/corpus/,
// which is what the app bundles. Run it before every build and whenever the
// client pushes entries:
//
//   dart run tool/sync_corpus.dart
//
// A root `.md` file is an entry when its front matter has a `type:` key, or
// when it is pasted straight from Obsidian in the Dense Obsidian layout
// (a `**Definitions**` or `**Etymology**` line, no front matter).
// The root files are never changed.

import 'dart:io';

import 'package:lexomasticon/features/corpus/data/corpus_discovery.dart';

export 'package:lexomasticon/features/corpus/data/corpus_discovery.dart'
    show CorpusPlan;

const String corpusDir = 'assets/corpus';

/// Decides which root files belong in the corpus. Reads, never writes.
CorpusPlan planCorpus(Directory root) => discoverCorpus(root);

/// Paths in [corpusDir] that differ from [plan]: missing, changed or stale.
List<String> corpusDrift(CorpusPlan plan, Directory root) {
  final Directory dir = Directory('${root.path}/$corpusDir');
  final Set<String> wanted = <String>{
    for (final slug in plan.included.keys) '$slug.md',
  };
  final List<String> drift = <String>[];
  if (dir.existsSync()) {
    for (final File f in dir.listSync().whereType<File>()) {
      final String name = f.uri.pathSegments.last;
      if (!wanted.contains(name)) {
        drift.add('stale: $name');
      }
    }
  }
  plan.included.forEach((slug, source) {
    final File target = File('${dir.path}/$slug.md');
    if (!target.existsSync()) {
      drift.add('missing: $slug.md');
    } else if (!_sameBytes(target, source)) {
      drift.add('changed: $slug.md');
    }
  });
  return drift;
}

bool _sameBytes(File a, File b) {
  final List<int> x = a.readAsBytesSync();
  final List<int> y = b.readAsBytesSync();
  if (x.length != y.length) {
    return false;
  }
  for (int i = 0; i < x.length; i++) {
    if (x[i] != y[i]) {
      return false;
    }
  }
  return true;
}

void main() {
  final Directory root = Directory.current;
  final CorpusPlan plan = planCorpus(root);
  final Directory dir = Directory('${root.path}/$corpusDir')
    ..createSync(recursive: true);
  final Set<String> wanted = <String>{
    for (final slug in plan.included.keys) '$slug.md',
  };
  for (final File f in dir.listSync().whereType<File>()) {
    if (!wanted.contains(f.uri.pathSegments.last)) {
      f.deleteSync();
    }
  }
  plan.included.forEach((slug, source) {
    source.copySync('${dir.path}/$slug.md');
  });

  stdout.writeln('Included (${plan.included.length}):');
  plan.included.forEach((slug, source) {
    stdout.writeln('  $slug.md  <-  ${source.uri.pathSegments.last}');
  });
  stdout.writeln(
    'Skipped (${plan.skipped.length}): ${plan.skipped.join(', ')}',
  );
  if (plan.nearMisses.isNotEmpty) {
    stdout.writeln(
      'Included, but please rename to .md: '
      '${plan.nearMisses.join(', ')}',
    );
  }
}
