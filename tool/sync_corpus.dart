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
//
// It also copies every root `.html` page (his offline extras, e.g. the
// tennis ready reckoner) to assets/extras/, spaces turned into dashes.

import 'dart:io';

import 'package:lexomasticon/features/corpus/data/corpus_discovery.dart';

export 'package:lexomasticon/features/corpus/data/corpus_discovery.dart'
    show CorpusPlan;

const String corpusDir = 'assets/corpus';
const String extrasDir = 'assets/extras';

/// Decides which root files belong in the corpus. Reads, never writes.
CorpusPlan planCorpus(Directory root) => discoverCorpus(root);

/// His root `.html` pages, by the file name they get in [extrasDir].
Map<String, File> planExtras(Directory root) => <String, File>{
  for (final File f in root.listSync().whereType<File>())
    if (f.uri.pathSegments.last.toLowerCase().endsWith('.html'))
      f.uri.pathSegments.last.replaceAll(' ', '-'): f,
};

/// Paths in [corpusDir] that differ from [plan]: missing, changed or stale.
List<String> corpusDrift(CorpusPlan plan, Directory root) =>
    _drift(<String, File>{
      for (final MapEntry<String, File> e in plan.included.entries)
        '${e.key}.md': e.value,
    }, Directory('${root.path}/$corpusDir'));

/// Pages in [extrasDir] that differ from the root `.html` files.
List<String> extrasDrift(Directory root) =>
    _drift(planExtras(root), Directory('${root.path}/$extrasDir'));

List<String> _drift(Map<String, File> wanted, Directory dir) {
  final List<String> drift = <String>[];
  if (dir.existsSync()) {
    for (final File f in dir.listSync().whereType<File>()) {
      final String name = f.uri.pathSegments.last;
      if (!wanted.containsKey(name)) {
        drift.add('stale: $name');
      }
    }
  }
  wanted.forEach((name, source) {
    final File target = File('${dir.path}/$name');
    if (!target.existsSync()) {
      drift.add('missing: $name');
    } else if (!_sameBytes(target, source)) {
      drift.add('changed: $name');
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

/// Makes [dir] hold exactly [wanted]: copies each, deletes the rest.
void _mirror(Map<String, File> wanted, Directory dir) {
  dir.createSync(recursive: true);
  for (final File f in dir.listSync().whereType<File>()) {
    if (!wanted.containsKey(f.uri.pathSegments.last)) {
      f.deleteSync();
    }
  }
  wanted.forEach((name, source) => source.copySync('${dir.path}/$name'));
}

void main() {
  final Directory root = Directory.current;
  final CorpusPlan plan = planCorpus(root);
  _mirror(<String, File>{
    for (final MapEntry<String, File> e in plan.included.entries)
      '${e.key}.md': e.value,
  }, Directory('${root.path}/$corpusDir'));
  final Map<String, File> extras = planExtras(root);
  _mirror(extras, Directory('${root.path}/$extrasDir'));

  stdout.writeln('Included (${plan.included.length}):');
  plan.included.forEach((slug, source) {
    stdout.writeln('  $slug.md  <-  ${source.uri.pathSegments.last}');
  });
  stdout.writeln(
    'Skipped (${plan.skipped.length}): ${plan.skipped.join(', ')}',
  );
  stdout.writeln('Extras (${extras.length}): ${extras.keys.join(', ')}');
  if (plan.nearMisses.isNotEmpty) {
    stdout.writeln(
      'Included, but please rename to .md: '
      '${plan.nearMisses.join(', ')}',
    );
  }
}
