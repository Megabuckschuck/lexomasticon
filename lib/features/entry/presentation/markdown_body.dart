import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/core/markdown/markdown_blocks.dart';
import 'package:lexomasticon/features/corpus/corpus_cubit.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/trail/open_entry.dart';

/// A section body as clean text: paragraphs and bulleted items, bold and
/// italic kept, `[[links]]` to words in the library tappable (they open
/// the word in place), links to words with no file yet dimmed.
class MarkdownBody extends StatelessWidget {
  const MarkdownBody(this.markdown, {super.key});

  final String markdown;

  @override
  Widget build(BuildContext context) {
    final spacing = context.design.spacing;
    // Rebuild when the library finishes loading, so links light up.
    context.watch<CorpusCubit>();
    final blocks = MarkdownBlocks.parse(markdown);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (var i = 0; i < blocks.length; i++)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : spacing.paragraphGap),
            child: _Block(blocks[i]),
          ),
      ],
    );
  }
}

class _Block extends StatelessWidget {
  const _Block(this.block);

  final MdBlock block;

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final text = LinkedText(runs: block.runs);
    if (block.kind != MdBlockKind.bullet) {
      return text;
    }
    final indent = design.spacing.listIndent;
    return Padding(
      padding: EdgeInsets.only(left: indent * block.depth),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: indent,
            child: Text(
              design.copy.entryListBullet,
              style: context.styles.entryMeta,
            ),
          ),
          Expanded(child: text),
        ],
      ),
    );
  }
}

/// Inline runs as one rich text with tappable links.
class LinkedText extends StatefulWidget {
  const LinkedText({super.key, required this.runs, this.textAlign});

  final List<MdRun> runs;
  final TextAlign? textAlign;

  @override
  State<LinkedText> createState() => _LinkedTextState();
}

class _LinkedTextState extends State<LinkedText> {
  final List<TapGestureRecognizer> _taps = <TapGestureRecognizer>[];

  void _clearTaps() {
    for (final t in _taps) {
      t.dispose();
    }
    _taps.clear();
  }

  @override
  void dispose() {
    _clearTaps();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final styles = context.styles;
    final copy = context.design.copy;
    _clearTaps();
    final spans = <InlineSpan>[];
    for (final run in widget.runs) {
      final link = run.link;
      if (link == null) {
        spans.add(
          TextSpan(
            text: run.text,
            style: run.bold ? styles.entryStrong : styles.entryBody,
          ).withItalic(run.italic),
        );
        continue;
      }
      final Entry? target = context.watchLinkTarget(link);
      if (target == null) {
        spans.add(
          TextSpan(
            text: run.text,
            style: styles.entryLinkMissing,
            semanticsLabel: copy.linkMissingLine(run.text),
          ),
        );
        continue;
      }
      final tap = TapGestureRecognizer()
        ..onTap = () => context.openEntry(target);
      _taps.add(tap);
      spans.add(
        TextSpan(text: run.text, style: styles.entryLink, recognizer: tap),
      );
    }
    return Text.rich(TextSpan(children: spans), textAlign: widget.textAlign);
  }
}

extension on TextSpan {
  TextSpan withItalic(bool italic) => italic
      ? TextSpan(
          text: text,
          style: style?.copyWith(fontStyle: FontStyle.italic),
        )
      : this;
}
