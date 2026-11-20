// Lists the word entries in a folder (the repo root). Reads, never writes.

import 'dart:io';

import 'package:lexomasticon/features/corpus/domain/corpus_discovery.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';

class CorpusPlan {
  /// Asset slug → root source file.
  final Map<String, File> included = <String, File>{};

  /// `.md` files left out (README, template, untyped notes).
  final List<String> skipped = <String>[];

  /// Entries included despite a misspelt extension (`,md`, none); listed so
  /// the client can rename them.
  final List<String> nearMisses = <String>[];
}

/// The entries directly in [root]. Subfolders (`funnel/`, `docs/`) are never
/// read.
CorpusPlan discoverCorpus(Directory root) {
  final CorpusPlan plan = CorpusPlan();
  // Links are never followed: a linked file could point anywhere.
  final List<File> files =
      root.listSync(followLinks: false).whereType<File>().toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  for (final File file in files) {
    final String name = file.uri.pathSegments.last;
    if (name.startsWith('.') ||
        !(kMarkdownExtension.hasMatch(name) || !name.contains('.'))) {
      continue;
    }
    if (isDeniedCorpusName(name) || !isCorpusSource(_read(file))) {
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
