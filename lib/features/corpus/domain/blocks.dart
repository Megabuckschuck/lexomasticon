// Display blocks for a section body. Pure Dart, built by the parser (in the
// isolate) so pages never re-parse markdown.

import 'package:lexomasticon/features/corpus/domain/entry.dart';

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
