import 'package:yaml/yaml.dart';

/// The YAML block at the very top of a file, split from the body.
class FrontMatter {
  const FrontMatter({required this.body, this.data, this.error});

  /// The parsed keys, or null when there is no (valid) front matter.
  final Map<String, Object?>? data;

  /// The lines after the closing `---` (all lines when there is no block).
  final List<String> body;

  /// Why the block couldn't be read, when it couldn't.
  final String? error;

  bool get isPresent => data != null;
}

/// Only a `---` on the first line opens front matter; later `---` lines are
/// horizontal rules. Never throws.
FrontMatter splitFrontMatter(List<String> lines) {
  if (lines.isEmpty || lines.first.trim() != '---') {
    return FrontMatter(body: lines);
  }
  final int close = lines.indexWhere(
    (l) => l.trim() == '---' || l.trim() == '...',
    1,
  );
  if (close < 0) {
    return FrontMatter(body: lines, error: 'no closing ---');
  }
  final List<String> body = lines.sublist(close + 1);
  final String yaml = lines.sublist(1, close).join('\n');
  try {
    final Object? doc = loadYaml(yaml);
    if (doc == null) {
      return FrontMatter(body: body, data: const <String, Object?>{});
    }
    if (doc is! YamlMap) {
      return FrontMatter(body: body, error: 'not a key: value block');
    }
    return FrontMatter(body: body, data: _plainMap(doc));
  } on YamlException catch (e) {
    return FrontMatter(body: body, error: e.message);
  }
}

Map<String, Object?> _plainMap(YamlMap map) => <String, Object?>{
  for (final e in map.entries) '${e.key}': _plain(e.value),
};

Object? _plain(Object? value) => switch (value) {
  final YamlMap m => _plainMap(m),
  final YamlList l => l.map(_plain).toList(growable: false),
  _ => value,
};
