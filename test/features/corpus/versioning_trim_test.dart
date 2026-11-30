import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexomasticon/features/corpus/domain/corpus_import.dart';
import 'package:lexomasticon/features/corpus/domain/versioning_trim.dart';

const String _fields =
    '* **Lexomasticon Edition**: 1.4 (Streamlined Architecture)\n'
    '* **Entry Status**: Unified Blueprint Seed Operational\n'
    '* **Corpus Location**: W-Series\n'
    '* **Revision State**: Dense Obsidian Unified Format';

void main() {
  test('### ### versioning (wisdom layout) with nothing after is unchanged', () {
    const String src =
        '## wisdom\n\n### definitions\nx\n\n---\n\n### ### versioning\n$_fields\n';
    final VersioningTrim t = trimAfterVersioning(src);
    expect(t.text, src);
    expect(t.removed, isEmpty);
  });

  test('chatter after the fields is removed and reported', () {
    const String src =
        '## w\n\n### versioning\n$_fields\n\nWould you like me to write the next word?\n';
    final VersioningTrim t = trimAfterVersioning(src);
    expect(t.text, '## w\n\n### versioning\n$_fields\n');
    expect(t.removed, contains('Would you like me'));
  });

  test('bullet- and key-shaped chatter is not kept as version metadata', () {
    const String src =
        '## w\n\n### versioning\n$_fields\n* **Next step**: draft "peckish"\n'
        'Status: ready for review\n';
    final VersioningTrim t = trimAfterVersioning(src);
    expect(t.text, '## w\n\n### versioning\n$_fields\n');
    expect(t.removed, contains('Next step'));
    expect(t.removed, contains('ready for review'));
  });

  test('a heading after versioning is trimmed too', () {
    const String src =
        '## w\n\n### versioning\n$_fields\n\n## Next entry ideas\n- a\n';
    expect(trimAfterVersioning(src).text, '## w\n\n### versioning\n$_fields\n');
  });

  test('a prose line starting "Versioning" never starts a block', () {
    const String src =
        '## w\n\n### usage examples\nVersioning pressure shaped the design.\nMore prose.\n';
    final VersioningTrim t = trimAfterVersioning(src);
    expect(t.text, src);
    expect(t.removed, isEmpty);
  });

  test('no versioning section: unchanged', () {
    const String src = '## w\n\n### definitions\nx\n';
    expect(trimAfterVersioning(src).text, src);
  });

  test('Dense Obsidian fixture: the one-line **Versioning** label is kept', () {
    final String src = File(
      'test/fixtures/corpus/dense-obsidian.md',
    ).readAsStringSync();
    final VersioningTrim clean = trimAfterVersioning(src);
    expect(clean.text.trimRight(), src.trimRight());
    final VersioningTrim chatty = trimAfterVersioning(
      '${src.trimRight()}\n\nShall I continue with the next entry?\n',
    );
    expect(chatty.text.trimRight(), src.trimRight());
    expect(chatty.removed, contains('Shall I continue'));
  });

  test(
    'bidiurnal-seismic pulse: paste artifact dropped, all 4 fields kept',
    () {
      // His real file as of 6da7416 (fixture: he has since rewritten it).
      final String src = File(
        'test/fixtures/corpus/bidiurnal-seismic-pulse-paste.md',
      ).readAsStringSync();
      final VersioningTrim t = trimAfterVersioning('$src\nAnything else?\n');
      final String tail = t.text.substring(t.text.indexOf('### versioning'));
      expect(tail, isNot(contains('Use code with caution')));
      for (final String f in <String>[
        'Lexomasticon Edition: 1.4',
        'Entry Status:',
        'Corpus Location: A-Series',
        'Revision State:',
      ]) {
        expect(tail, contains(f));
      }
      expect(t.removed, contains('Use code with caution'));
      expect(t.removed, contains('Anything else?'));
    },
  );

  test('two entries in one bulk file are split first, then each trimmed', () {
    const String one =
        '## alpha\n\n### definitions\na\n\n### versioning\n$_fields';
    const String two =
        '## beta\n\n### definitions\nb\n\n### versioning\n$_fields';
    final List<String> pieces = splitBulkFile(
      '$one\n\nchatter between\n\n$two\n\nchatter at end\n',
    );
    expect(pieces, hasLength(2));
    final List<String> trimmed = <String>[
      for (final String p in pieces) trimAfterVersioning(p).text.trimRight(),
    ];
    expect(trimmed, <String>[one, two]);
  });

  test('a versioning heading with no version fields trims nothing', () {
    const String entry =
        '## word\n\n### versioning\nRelease history: drafted twice.\n\n'
        '### synonyms\n* alike\n';
    final VersioningTrim t = trimAfterVersioning(entry);
    expect(t.text, entry);
    expect(t.removed, isEmpty);
  });
}
