import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/corpus/domain/blocks.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/trail/open_entry.dart';

/// Section blocks as clean text: paragraphs and bulleted items, bold and
/// italic as styles, `[[links]]` live (see [LinkedText]).
class MarkdownBody extends StatelessWidget {
  const MarkdownBody(this.blocks, {super.key, this.leading});

  final List<MdBlock> blocks;

  /// Put before the first block's text (the crimson headword run-in).
  final List<InlineSpan>? leading;

  @override
  Widget build(BuildContext context) {
    final spacing = context.design.spacing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (var i = 0; i < blocks.length; i++)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : spacing.paragraphGap),
            child: _Block(blocks[i], leading: i == 0 ? leading : null),
          ),
      ],
    );
  }
}

class _Block extends StatelessWidget {
  const _Block(this.block, {this.leading});

  final MdBlock block;
  final List<InlineSpan>? leading;

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final text = LinkedText(runs: block.runs, leading: leading);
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

/// Inline runs as one rich text. A link to a word in the library is
/// underlined and opens it in The Works; a link to a word with no file is
/// dimmed and a tap only shows a short notice.
class LinkedText extends StatefulWidget {
  const LinkedText({
    super.key,
    required this.runs,
    this.leading,
    this.textAlign,
  });

  final List<MdRun> runs;
  final List<InlineSpan>? leading;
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

  TapGestureRecognizer _tap(VoidCallback onTap) {
    final tap = TapGestureRecognizer()..onTap = onTap;
    _taps.add(tap);
    return tap;
  }

  @override
  Widget build(BuildContext context) {
    final styles = context.styles;
    final copy = context.design.copy;
    _clearTaps();
    final spans = <InlineSpan>[...?widget.leading];
    for (final run in widget.runs) {
      final link = run.link;
      if (link == null) {
        final base = run.bold ? styles.entryStrong : styles.entryBody;
        spans.add(
          TextSpan(
            text: run.text,
            style: run.italic
                ? base.copyWith(fontStyle: FontStyle.italic)
                : base,
          ),
        );
        continue;
      }
      final Entry? target = context.watchLinkTarget(link);
      spans.add(
        target == null
            ? TextSpan(
                text: run.text,
                style: styles.entryLinkMissing,
                semanticsLabel: copy.linkMissingLine(run.text),
                recognizer: _tap(() => context.showLinkUnavailable(run.text)),
              )
            : TextSpan(
                text: run.text,
                style: styles.entryLink,
                recognizer: _tap(() => context.openLinked(target)),
              ),
      );
    }
    return Text.rich(TextSpan(children: spans), textAlign: widget.textAlign);
  }
}

/// One linked word as a button (link rows and the Continuum Trail): at
/// least the minimum tap size, underlined when it opens a word, dimmed when
/// the word has no file (a tap then shows the notice).
class LinkWord extends StatelessWidget {
  const LinkWord({super.key, required this.label, required this.link});

  final String label;
  final LinkRef link;

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final styles = context.styles;
    final target = context.watchLinkTarget(link);
    final missing = target == null;
    // The button node keeps the tap action; the label inside says what
    // the word is (and when it has no entry yet).
    return TextButton(
      key: UiKeys.link(link.target),
      onPressed: missing
          ? () => context.showLinkUnavailable(label)
          : () => context.openLinked(target),
      style: TextButton.styleFrom(
        minimumSize: Size.square(design.sizes.minTapTarget),
      ),
      child: Semantics(
        link: !missing,
        label: missing ? design.copy.linkMissingLine(label) : label,
        excludeSemantics: true,
        child: Text(
          label,
          style: missing ? styles.entryLinkMissing : styles.entryLink,
        ),
      ),
    );
  }
}
