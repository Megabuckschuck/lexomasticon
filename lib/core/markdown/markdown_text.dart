import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:markdown/markdown.dart' as md;

/// Turns markdown snippets into the plain text shown on the canvas.
abstract final class MarkdownText {
  /// `[[target#heading|label]]`: group 1 target, 2 heading, 3 alias.
  /// A slip with one opening bracket (`[target]]`) reads as a link too.
  static final RegExp wikiLink = RegExp(
    r'\[\[?([^\[\]|#]+)(#[^\]|]*)?(?:\|([^\]]+))?\]\]',
  );

  static final RegExp _lineMarker = RegExp(
    r'^[ \t]*(?:#{1,6}[ \t]+|>[ \t]?|[*+-][ \t]+|\d+[.)][ \t]+)',
    multiLine: true,
  );
  static final RegExp _htmlTag = RegExp(r'</?[a-zA-Z][^>]*>');

  /// `[image_aJCidX.png]` (or `[image_a.png, image_b.png]`) placeholders
  /// left by pasting from an AI chat.
  static final RegExp imageArtifact = RegExp(r'\s?\[image_[^\[\]]*\]');

  /// [text] without [imageArtifact]s or code marks. Copilot wraps words and
  /// links in backticks (`` `[[mare]]` ``); the canvas shows code as plain
  /// text anyway, and a mark split from its pair by a link would show.
  static String stripArtifacts(String text) =>
      text.replaceAll(imageArtifact, '').replaceAll('`', '');
  static final RegExp _space = RegExp(r'\s+');

  /// An unmatched `**` the parser left as text (benford’s-law.md ends lines
  /// with one); a `**` between two word characters (`2**3`) is literal.
  static final RegExp _strayBold = RegExp(r'(?<!\w)\*\*|\*\*(?!\w)');

  /// The links in [text], in order, de-duplicated.
  static List<LinkRef> links(String text) => <LinkRef>{
    for (final m in wikiLink.allMatches(text))
      LinkRef(m.group(1)!.trim(), fixCase((m.group(3) ?? m.group(1)!).trim())),
  }.toList(growable: false);

  /// Plain text: wiki-links become their label, inline markdown, list and
  /// heading markers, HTML tags and image placeholders are removed,
  /// whitespace is collapsed.
  /// Arrows and dashes the author typed (`->`, `—`) are kept, and
  /// [kFixedCaseWords] get their fixed casing.
  static String toPlain(String text) {
    final String linked = stripArtifacts(
      text,
    ).replaceAllMapped(wikiLink, (m) => (m.group(3) ?? m.group(1)!).trim());
    final String unmarked = linked.replaceAll(_lineMarker, '');
    final List<md.Node> nodes = md.Document(
      encodeHtml: false,
    ).parseInline(unmarked);
    final String plain = nodes
        .map((n) => n.textContent)
        .join()
        .replaceAll(_strayBold, '');
    return fixCase(
      plain.replaceAll(_htmlTag, '').replaceAll(_space, ' ').trim(),
    );
  }
}
