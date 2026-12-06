import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/poetry/poetry_cubit.dart';
import 'package:lexomasticon/features/poetry/poetry_labels.dart';

/// The right column: writing notice or error, the poem with its seed words
/// in crimson, and the two boxes under it. Drawn only from the result
/// snapshot, never from the live form.
class PoetryOutput extends StatelessWidget {
  const PoetryOutput({super.key});

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final copy = design.copy.poetry;
    final styles = context.styles;
    final PoetryState state = context.watch<PoetryCubit>().state;
    final PoemResult? result = state.result;
    final gap = SizedBox(height: design.spacing.paragraphGap);
    // Landscape: the two boxes side by side (his file); portrait: stacked.
    final Size size = MediaQuery.sizeOf(context);
    final bool sideBySide = size.width > size.height;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (state.status == PoetryStatus.writing)
          Text(
            copy.writing,
            key: UiKeys.poetryWriting,
            style: styles.entryMeta,
          ),
        if (state.status == PoetryStatus.error && state.error != null)
          Text(
            copy.failure(state.error!),
            key: UiKeys.poetryError,
            style: styles.entryMeta,
          ),
        if (result != null) ...<Widget>[
          gap,
          _Poem(result: result),
          gap,
          _Boxes(
            sideBySide: sideBySide,
            gap: design.spacing.paragraphGap,
            shape: _Box(
              boxKey: UiKeys.poetryShapeBox,
              title: copy.shapeTitle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  for (final String line in copy.shapeLines(result.shape))
                    Text(line, style: styles.entryMeta),
                ],
              ),
            ),
            note: _Box(
              boxKey: UiKeys.poetryNoteBox,
              title: copy.noteTitle,
              child: result.noteFailed
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(copy.noteFailed, style: styles.entryMeta),
                        TextButton(
                          key: UiKeys.poetryNoteRetry,
                          onPressed: state.canRetryNote
                              ? context.read<PoetryCubit>().retryNote
                              : null,
                          child: Text(copy.noteRetry, style: styles.canopyLink),
                        ),
                      ],
                    )
                  : Text(result.note ?? copy.writing, style: styles.entryMeta),
            ),
          ),
        ],
      ],
    );
  }
}

/// The two boxes: a row in landscape, a column in portrait.
class _Boxes extends StatelessWidget {
  const _Boxes({
    required this.sideBySide,
    required this.gap,
    required this.shape,
    required this.note,
  });

  final bool sideBySide;
  final double gap;
  final Widget shape;
  final Widget note;

  @override
  Widget build(BuildContext context) {
    if (!sideBySide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          shape,
          SizedBox(height: gap),
          note,
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(child: shape),
          SizedBox(width: gap),
          Expanded(child: note),
        ],
      ),
    );
  }
}

/// Crisp white verse; the seed's words in crimson. A new poem scrolls
/// itself into view.
class _Poem extends StatefulWidget {
  const _Poem({required this.result});

  final PoemResult result;

  @override
  State<_Poem> createState() => _PoemState();
}

class _PoemState extends State<_Poem> {
  @override
  void initState() {
    super.initState();
    _reveal();
  }

  @override
  void didUpdateWidget(_Poem old) {
    super.didUpdateWidget(old);
    if (old.result.poem != widget.result.poem) {
      _reveal();
    }
  }

  void _reveal() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) {
      Scrollable.ensureVisible(
        context,
        duration: context.designRead.motion.pageTransition,
      );
    }
  });

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final TextStyle body = context.styles.entryBody.copyWith(
      color: design.colors.textPrimary,
    );
    // The brighter crimson (entryHeadword) keeps body-size text readable.
    final TextStyle crimson = body.copyWith(color: design.colors.entryHeadword);
    final List<TextSpan> spans = <TextSpan>[];
    int at = 0;
    for (final (int start, int end) in widget.result.seedRanges) {
      if (start > at) {
        spans.add(TextSpan(text: widget.result.poem.substring(at, start)));
      }
      spans.add(
        TextSpan(
          text: widget.result.poem.substring(start, end),
          style: crimson,
        ),
      );
      at = end;
    }
    if (at < widget.result.poem.length) {
      spans.add(TextSpan(text: widget.result.poem.substring(at)));
    }
    return Text.rich(
      TextSpan(style: body, children: spans),
      key: UiKeys.poetryPoem,
    );
  }
}

/// A plain bordered box, like the Lexical Family box.
class _Box extends StatelessWidget {
  const _Box({required this.boxKey, required this.title, required this.child});

  final Key boxKey;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    return Container(
      key: boxKey,
      padding: EdgeInsets.all(design.spacing.familyBoxPadding),
      decoration: BoxDecoration(
        border: Border.all(
          color: design.colors.familyBoxBorder,
          width: design.sizes.familyBoxBorderWidth,
        ),
        borderRadius: BorderRadius.circular(design.sizes.familyBoxCornerRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: context.styles.rowLabel),
          SizedBox(height: design.spacing.paragraphGap),
          child,
        ],
      ),
    );
  }
}
