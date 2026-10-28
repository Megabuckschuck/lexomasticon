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

import 'package:lexomasticon/core/markdown/entry_parser.dart';
import 'package:lexomasticon/core/markdown/front_matter.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';

const String corpusDir = 'assets/corpus';

final List<RegExp> _denied = <RegExp>[
  RegExp(
    r'^(README|TEMPLATE|CLAUDE|PROJECT_CONTEXT)\.md$',
    caseSensitive: false,
  ),
  RegExp(r'^test-file-.*\.md$', caseSensitive: false),
  RegExp(r'^text-file-.*\.md$', caseSensitive: false),
];

class CorpusPlan {
  /// Asset slug → root source file.
  final Map<String, File> included = <String, File>{};
  final List<String> skipped = <String>[];

  /// Typed root files included despite a misspelt extension (`,md`, none);
  /// listed so the client can rename them.
  final List<String> nearMisses = <String>[];
}

// `**Etymology**` labels, or `### etymology` headings as in Epicheirema.md.
final RegExp _denseLabel = RegExp(
  r'^(?:\*\*(?:definitions?|etymology)\*\*|#{2,6}\s*(?:definitions?|etymology)\s*$)',
  caseSensitive: false,
  multiLine: true,
);

bool _hasType(String source) {
  final FrontMatter fm = splitFrontMatter(cleanLines(source));
  return fm.data?.containsKey('type') ??
      (!fm.isPresent && _denseLabel.hasMatch(source));
}

/// Decides which root files belong in the corpus. Reads, never writes.
CorpusPlan planCorpus(Directory root) {
  final CorpusPlan plan = CorpusPlan();
  final List<File> files = root.listSync().whereType<File>().toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  for (final File file in files) {
    final String name = file.uri.pathSegments.last;
    if (name.startsWith('.')) {
      continue;
    }
    // `.md`, its common slips (`,md`, `.MD`, `.markdown`) or no extension.
    final bool candidate =
        kMarkdownExtension.hasMatch(name) || !name.contains('.');
    if (!candidate) {
      continue;
    }
    if (_denied.any((r) => r.hasMatch(name)) || !_hasType(_read(file))) {
      if (name.endsWith('.md')) {
        plan.skipped.add(name);
      }
      continue;
    }
    if (!name.endsWith('.md')) {
      plan.nearMisses.add(name);
    }
    plan.included[slugForFileName(name)] = file;
  }
  return plan;
}

String _read(File file) {
  try {
    return file.readAsStringSync();
  } on FileSystemException {
    return '';
  }
}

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
