import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:markdown/markdown.dart' as md;

/// Turns markdown snippets into the plain text shown on the canvas.
abstract final class MarkdownText {
  /// `[[target#heading|label]]`: group 1 target, 2 heading, 3 alias.
  static final RegExp wikiLink = RegExp(
    r'\[\[([^\]|#]+)(#[^\]|]*)?(?:\|([^\]]+))?\]\]',
  );

  static final RegExp _lineMarker = RegExp(
    r'^[ \t]*(?:#{1,6}[ \t]+|>[ \t]?|[*+-][ \t]+|\d+[.)][ \t]+)',
    multiLine: true,
  );
  static final RegExp _htmlTag = RegExp(r'</?[a-zA-Z][^>]*>');
  static final RegExp _space = RegExp(r'\s+');

  /// The links in [text], in order, de-duplicated.
  static List<LinkRef> links(String text) => <LinkRef>{
    for (final m in wikiLink.allMatches(text))
      LinkRef(m.group(1)!.trim(), fixCase((m.group(3) ?? m.group(1)!).trim())),
  }.toList(growable: false);

  /// Plain text: wiki-links become their label, inline markdown, list and
  /// heading markers and HTML tags are removed, whitespace is collapsed.
  /// Arrows and dashes the author typed (`->`, `—`) are kept, and
  /// [kFixedCaseWords] get their fixed casing.
  static String toPlain(String text) {
    final String linked = text.replaceAllMapped(
      wikiLink,
      (m) => (m.group(3) ?? m.group(1)!).trim(),
    );
    final String unmarked = linked.replaceAll(_lineMarker, '');
    final List<md.Node> nodes = md.Document(
      encodeHtml: false,
    ).parseInline(unmarked);
    final String plain = nodes.map((n) => n.textContent).join();
    return fixCase(
      plain.replaceAll(_htmlTag, '').replaceAll(_space, ' ').trim(),
    );
  }
}
