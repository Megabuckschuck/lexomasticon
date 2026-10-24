import 'package:lexomasticon/core/markdown/markdown_text.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:markdown/markdown.dart' as md;

/// A piece of inline text: plain, bold and/or italic, or a wiki-link.
class MdRun {
  const MdRun(this.text, {this.bold = false, this.italic = false, this.link});

  final String text;
  final bool bold;
  final bool italic;

  /// Set for a `[[wiki-link]]`; [text] is then its label.
  final LinkRef? link;

  @override
  bool operator ==(Object other) =>
      other is MdRun &&
      other.text == text &&
      other.bold == bold &&
      other.italic == italic &&
      other.link == link;

  @override
  int get hashCode => Object.hash(text, bold, italic, link);

  @override
  String toString() => link != null
      ? '[[$text]]'
      : bold
      ? '**$text**'
      : italic
      ? '_${text}_'
      : text;
}

enum MdBlockKind { paragraph, bullet }

/// A paragraph or one list item, as inline runs. [depth] is the list
/// nesting (0 for top-level items and paragraphs).
class MdBlock {
  const MdBlock(this.kind, this.runs, {this.depth = 0});

  final MdBlockKind kind;
  final List<MdRun> runs;
  final int depth;

  String get plainText => runs.map((r) => r.text).join();

  @override
  String toString() =>
      '${kind == MdBlockKind.bullet ? '${'  ' * depth}* ' : ''}${runs.join()}';
}

/// Turns a section body into display blocks with no markdown symbols left:
/// paragraphs and list items made of plain, bold, italic and link runs.
/// Pure Dart; never throws.
abstract final class MarkdownBlocks {
  static final RegExp _bullet = RegExp(r'^([ \t]*)(?:[*+-]|\d+[.)])[ \t]+');
  static final RegExp _rule = RegExp(r'^[ \t]*(?:-{3,}|\*{3,}|_{3,})[ \t]*$');
  static final RegExp _fence = RegExp(r'^[ \t]*(?:```|~~~)');
  static final RegExp _quote = RegExp(r'^[ \t]*>[ \t]?');
  static final RegExp _heading = RegExp(r'^[ \t]*#{1,6}[ \t]+');
  static final RegExp _htmlTag = RegExp(r'</?[a-zA-Z][^>]*>');
  static final RegExp _arrow = RegExp(r'\s*-+>\s*');
  static final RegExp _space = RegExp(r'\s+');

  static List<MdBlock> parse(String body) {
    try {
      return _parse(body);
    } catch (_) {
      final String plain = MarkdownText.toPlain(body);
      return plain.isEmpty
          ? const <MdBlock>[]
          : <MdBlock>[
              MdBlock(MdBlockKind.paragraph, <MdRun>[MdRun(plain)]),
            ];
    }
  }

  static List<MdBlock> _parse(String body) {
    final List<MdBlock> blocks = <MdBlock>[];
    final List<String> para = <String>[];
    MdBlockKind kind = MdBlockKind.paragraph;
    int depth = 0;

    void flush() {
      if (para.isNotEmpty) {
        final List<MdRun> runs = inline(para.join(' '));
        if (runs.isNotEmpty) {
          blocks.add(MdBlock(kind, runs, depth: depth));
        }
      }
      para.clear();
      kind = MdBlockKind.paragraph;
      depth = 0;
    }

    for (final String raw in body.split('\n')) {
      if (raw.trim().isEmpty || _rule.hasMatch(raw) || _fence.hasMatch(raw)) {
        flush();
        continue;
      }
      final String line = raw
          .replaceFirst(_quote, '')
          .replaceFirst(_heading, '');
      final RegExpMatch? item = _bullet.firstMatch(line);
      if (item != null) {
        flush();
        kind = MdBlockKind.bullet;
        depth = item.group(1)!.replaceAll('\t', '  ').length ~/ 2;
        para.add(line.substring(item.end));
        continue;
      }
      para.add(line.trim());
    }
    flush();
    return blocks;
  }

  /// Inline markdown to runs. Wiki-links become link runs labelled like
  /// [MarkdownText.links]; `->` arrows become `→`; whitespace collapses.
  static List<MdRun> inline(String text) {
    text = MarkdownText.stripArtifacts(text);
    final List<MdRun> runs = <MdRun>[];
    int at = 0;
    for (final RegExpMatch m in MarkdownText.wikiLink.allMatches(text)) {
      _addInline(runs, text.substring(at, m.start));
      final LinkRef ref = MarkdownText.links(m.group(0)!).first;
      runs.add(MdRun(ref.label, link: ref));
      at = m.end;
    }
    _addInline(runs, text.substring(at));
    return _tidy(runs);
  }

  static void _addInline(List<MdRun> runs, String text) {
    if (text.isEmpty) {
      return;
    }
    final List<md.Node> nodes = md.Document(
      encodeHtml: false,
    ).parseInline(text.replaceAll(_htmlTag, ''));
    for (final md.Node node in nodes) {
      _walk(node, runs, bold: false, italic: false);
    }
  }

  static void _walk(
    md.Node node,
    List<MdRun> runs, {
    required bool bold,
    required bool italic,
  }) {
    if (node is md.Element) {
      final bool b = bold || node.tag == 'strong';
      final bool i = italic || node.tag == 'em';
      for (final md.Node child in node.children ?? const <md.Node>[]) {
        _walk(child, runs, bold: b, italic: i);
      }
      return;
    }
    runs.add(MdRun(node.textContent, bold: bold, italic: italic));
  }

  /// Collapses spaces, turns arrows into `→`, fixes casing, merges
  /// neighbouring plain runs and trims the ends.
  static List<MdRun> _tidy(List<MdRun> runs) {
    final List<MdRun> out = <MdRun>[];
    for (final MdRun r in runs) {
      final String t = fixCase(
        r.link != null
            ? r.text
            : r.text.replaceAll(_arrow, ' → ').replaceAll(_space, ' '),
      );
      if (t.isEmpty) {
        continue;
      }
      final MdRun run = MdRun(t, bold: r.bold, italic: r.italic, link: r.link);
      final MdRun? last = out.isEmpty ? null : out.last;
      if (last != null &&
          last.link == null &&
          run.link == null &&
          last.bold == run.bold &&
          last.italic == run.italic) {
        out[out.length - 1] = MdRun(
          (last.text + run.text).replaceAll(_space, ' '),
          bold: run.bold,
          italic: run.italic,
        );
      } else {
        out.add(run);
      }
    }
    if (out.isNotEmpty && out.first.link == null) {
      final MdRun f = out.first;
      out[0] = MdRun(f.text.trimLeft(), bold: f.bold, italic: f.italic);
    }
    if (out.isNotEmpty && out.last.link == null) {
      final MdRun l = out.last;
      out[out.length - 1] = MdRun(
        l.text.trimRight(),
        bold: l.bold,
        italic: l.italic,
      );
    }
    return out.where((r) => r.text.isNotEmpty).toList(growable: false);
  }
}
