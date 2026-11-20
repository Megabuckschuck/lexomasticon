// Every template entry ends with its versioning block. AI writers often add
// chatter after it ("Would you like me to…"); this keeps the block and drops
// whatever follows. Run it on one entry at a time (split bulk files first).
// Pure Dart.

/// The four version fields every template entry carries, in order.
const List<String> kVersionFields = <String>[
  'Lexomasticon Edition',
  'Entry Status',
  'Corpus Location',
  'Revision State',
];

class VersioningTrim {
  const VersioningTrim(this.text, this.removed);

  /// The entry with nothing after its versioning block.
  final String text;

  /// What was cut ('' when nothing was), for the author's report.
  final String removed;
}

/// `### versioning`, `## Versioning`, `### ### versioning`.
final RegExp _heading = RegExp(
  r'^\s*#{2,4}(?:\s*#{1,3})?\s*versioning\s*$',
  caseSensitive: false,
);

/// `**Versioning**`, `* **Versioning**:` or `Versioning:` alone on its line,
/// or `**Versioning** Lexomasticon Edition: 0.9 • …` with the fields inline.
final RegExp _label = RegExp(
  r'^\s*(?:[*\-•]\s*)?(?:\*\*versioning\*\*\s*:?(.*)|versioning\s*:\s*)$',
  caseSensitive: false,
);

final RegExp _field = RegExp(
  '^\\s*(?:[*\\-•]\\s*)?(?:\\*\\*)?(?:${kVersionFields.join('|')})'
  r'(?:\*\*)?\s*:(?:\*\*)?\s*\S',
  caseSensitive: false,
);

/// Copy-paste leftovers between the heading and the fields.
final RegExp _artifact = RegExp(
  r'^\s*(?:use code with caution\.?|```\w*)\s*$',
  caseSensitive: false,
);

VersioningTrim trimAfterVersioning(String entry) {
  final List<String> lines = entry.split('\n');
  int start = -1;
  bool inline = false;
  for (int i = 0; i < lines.length; i++) {
    final RegExpMatch? label = _label.firstMatch(lines[i]);
    if (_heading.hasMatch(lines[i]) || label != null) {
      start = i;
      inline = (label?.group(1) ?? '').trim().isNotEmpty;
    }
  }
  if (start < 0) {
    return VersioningTrim(entry, '');
  }
  final List<String> kept = lines.sublist(0, start + 1);
  final List<String> removed = <String>[];
  int i = start + 1;
  if (!inline) {
    for (; i < lines.length; i++) {
      final String line = lines[i];
      if (_field.hasMatch(line)) {
        kept.add(line);
      } else if (_artifact.hasMatch(line)) {
        removed.add(line);
      } else if (line.trim().isNotEmpty) {
        break;
      } else if (i + 1 < lines.length && _field.hasMatch(lines[i + 1])) {
        kept.add(line);
      }
    }
  }
  // A "versioning" heading without any version field is a real section:
  // nothing after it is chatter, so nothing is trimmed.
  if (!inline && !kept.skip(start + 1).any(_field.hasMatch)) {
    return VersioningTrim(entry, '');
  }
  removed.addAll(lines.sublist(i).where((l) => l.trim().isNotEmpty));
  if (removed.isEmpty) {
    return VersioningTrim(entry, '');
  }
  return VersioningTrim('${kept.join('\n').trimRight()}\n', removed.join('\n'));
}
