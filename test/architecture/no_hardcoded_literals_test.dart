import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

// "No hard-coded values" guard.
//
// Scope: every .dart file under lib/features/**/presentation/, plus
// lib/app/app.dart. Literals belong in lib/core/design/ (and test keys in
// lib/app/ui_keys.dart), which are not scanned. A line may opt out with a
// trailing `// literal-ok: <reason>` comment; exemptions are counted.

class _Rule {
  const _Rule(this.name, this.pattern);

  final String name;
  final RegExp pattern;
}

class _Hit {
  const _Hit(this.file, this.line, this.rule, this.snippet);

  final String file;
  final int line;
  final String rule;
  final String snippet;

  @override
  String toString() => '$file:$line [$rule] $snippet';
}

class _ScanResult {
  const _ScanResult(this.hits, this.exemptions);

  final List<_Hit> hits;
  final int exemptions;
}

const String _exemptMarker = '// literal-ok:';

const Set<String> _allowedNumbers = <String>{'0', '0.0', '1', '1.0'};

final List<_Rule> _rules = <_Rule>[
  _Rule('string_single', RegExp(r"'[^']*'")),
  _Rule('string_double', RegExp(r'"[^"]*"')),
  _Rule('number', RegExp(r'(?<![\w.$])\d+(?:\.\d+)?(?![\w.])')),
  _Rule('hex', RegExp(r'\b0[xX][0-9a-fA-F]+')),
  _Rule('color_ctor', RegExp(r'\bColor\(')),
  _Rule('colors', RegExp(r'\bColors\.(?!transparent\b)')),
  _Rule('icons', RegExp(r'\bIcons\.')),
  _Rule('duration', RegExp(r'\bDuration\(')),
  _Rule('font_weight', RegExp(r'\bFontWeight\.w\d')),
  _Rule('text_style', RegExp(r'\bTextStyle\(')),
];

/// Removes `//` and `/* */` comments. [inBlock] carries block-comment state
/// across lines; the returned record holds the code and the new state.
(String, bool) _stripComments(String line, bool inBlock) {
  final StringBuffer code = StringBuffer();
  String rest = line;
  bool insideBlock = inBlock;
  while (rest.isNotEmpty) {
    if (insideBlock) {
      final int end = rest.indexOf('*/');
      if (end < 0) {
        rest = '';
      } else {
        rest = rest.substring(end + 2);
        insideBlock = false;
      }
      continue;
    }
    final int lineComment = rest.indexOf('//');
    final int blockStart = rest.indexOf('/*');
    if (lineComment >= 0 && (blockStart < 0 || lineComment < blockStart)) {
      code.write(rest.substring(0, lineComment));
      rest = '';
    } else if (blockStart >= 0) {
      code.write(rest.substring(0, blockStart));
      rest = rest.substring(blockStart + 2);
      insideBlock = true;
    } else {
      code.write(rest);
      rest = '';
    }
  }
  return (code.toString(), insideBlock);
}

_ScanResult _scanSource(String file, String source) {
  final List<_Hit> hits = <_Hit>[];
  int exemptions = 0;
  bool inBlock = false;
  final List<String> lines = source.split('\n');
  for (int index = 0; index < lines.length; index++) {
    final String raw = lines[index];
    // Strip first so block-comment state stays in sync on exempted lines.
    final (String stripped, bool stillInBlock) = _stripComments(raw, inBlock);
    inBlock = stillInBlock;
    if (raw.contains(_exemptMarker)) {
      exemptions++;
      continue;
    }
    final String code = stripped.trim();
    if (code.isEmpty ||
        code.startsWith('import ') ||
        code.startsWith('export ') ||
        code.startsWith('part ')) {
      continue;
    }
    for (final _Rule rule in _rules) {
      for (final RegExpMatch match in rule.pattern.allMatches(code)) {
        if (rule.name == 'number' && _allowedNumbers.contains(match[0])) {
          continue;
        }
        hits.add(_Hit(file, index + 1, rule.name, raw.trim()));
      }
    }
  }
  return _ScanResult(hits, exemptions);
}

List<File> _filesInScope() {
  final List<File> files = <File>[];
  for (final FileSystemEntity entity in Directory(
    'lib/features',
  ).listSync(recursive: true)) {
    final String path = entity.path.replaceAll(r'\', '/');
    if (entity is File &&
        path.endsWith('.dart') &&
        path.contains('/presentation/')) {
      files.add(entity);
    }
  }
  files
    ..add(File('lib/app/app.dart'))
    ..sort((File a, File b) => a.path.compareTo(b.path));
  return files;
}

const String _fixture = r'''
final a = 'single';
final b = "double";
final c = width * 12;
final d = 0xFF1C1F24;
final e = Color(c);
final f = Colors.red;
final g = Icons.home;
final h = Duration(milliseconds: ms);
final i = FontWeight.w700;
final j = TextStyle(fontSize: size);
final clean = Colors.transparent + a * 0 + b * 1 + c * 0.0 + d * 1.0; // 'x' 42
final ok = width * 3; // literal-ok: fixture exemption
/* block 'comment' 7 */ final k = m;
/* opens
   'inside' 99
*/ final l = n;
import 'package:x/y.dart';
''';

void main() {
  test('scanner self-test: every rule fires exactly where expected', () {
    final _ScanResult result = _scanSource('fixture', _fixture);
    expect(
      result.hits.map((_Hit hit) => '${hit.rule}@${hit.line}').toList(),
      <String>[
        'string_single@1',
        'string_double@2',
        'number@3',
        'hex@4',
        'color_ctor@5',
        'colors@6',
        'icons@7',
        'duration@8',
        'font_weight@9',
        'text_style@10',
      ],
    );
    expect(result.exemptions, 1);
    expect(
      _rules.map((_Rule rule) => rule.name).toSet(),
      result.hits.map((_Hit hit) => hit.rule).toSet(),
      reason: 'every rule must be proven by the fixture',
    );
  });

  test('presentation code and app.dart contain no hard-coded values', () {
    final List<File> files = _filesInScope();
    final List<_Hit> hits = <_Hit>[];
    int exemptions = 0;
    for (final File file in files) {
      final _ScanResult result = _scanSource(
        file.path,
        file.readAsStringSync(),
      );
      hits.addAll(result.hits);
      exemptions += result.exemptions;
    }
    debugPrint(
      'Literal scan: ${files.length} files, $exemptions literal-ok '
      'exemption(s).',
    );

    expect(files.length, greaterThanOrEqualTo(12));
    expect(hits, isEmpty, reason: hits.join('\n'));
    expect(
      exemptions,
      0,
      reason:
          'literal-ok exemptions must be documented (docs/DEVELOPMENT.md) '
          'before this number is raised',
    );
  });
}
