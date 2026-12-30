import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/search/search_cubit.dart';

/// The search drop-down (M8): the whole library, opened at the closest word
/// and scrolling both ways, and beside them the entries
/// whose meaning mentions the typed text.
class SearchPredictions extends StatelessWidget {
  const SearchPredictions({
    super.key,
    required this.width,
    required this.maxHeight,
  });

  final double width;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final SearchState state = context.watch<SearchCubit>().state;
    // Part of the search field for taps, so touching the list doesn't close
    // the keyboard and move the row away from the finger.
    return TextFieldTapRegion(
      child: Container(
        key: UiKeys.predictions,
        width: width,
        constraints: BoxConstraints(maxHeight: maxHeight),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: design.colors.surface,
          border: Border.all(
            color: design.colors.familyBoxBorder,
            width: design.sizes.familyBoxBorderWidth,
          ),
          borderRadius: BorderRadius.circular(
            design.sizes.familyBoxCornerRadius,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: _Words(
                key: ObjectKey(state),
                heading: design.copy.closestWords,
                words: state.closestWords,
                closest: state.closest,
                itemKey: UiKeys.prediction,
              ),
            ),
            if (state.meaningMatches.isNotEmpty)
              Expanded(
                key: UiKeys.predictionsMeaning,
                child: _Words(
                  key: ObjectKey(state.meaningMatches),
                  heading: design.copy.meaningMatches,
                  words: state.meaningMatches,
                  itemKey: UiKeys.meaningMatch,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One column: its heading stays put while the words scroll. Keyed so
/// that every search opens with the closest one in view.
class _Words extends StatefulWidget {
  const _Words({
    super.key,
    required this.heading,
    required this.words,
    required this.itemKey,
    this.closest,
  });

  final String heading;
  final List<Entry> words;
  final Key Function(String id) itemKey;

  /// Index of the closest word, shown in crimson.
  final int? closest;

  @override
  State<_Words> createState() => _WordsState();
}

class _WordsState extends State<_Words> {
  /// Made at the first layout, when the list's height is known.
  ScrollController? _scroll;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  double? _height;
  double? _rowHeight;

  /// Opens with `predictiveBefore` words above the closest one, or fewer when
  /// the list is too short to show it then. It comes back into view when the
  /// keyboard, a rotation or a new text size moves it out, unless the reader
  /// has scrolled away.
  ScrollController _controllerFor(double height, double rowHeight) {
    final int closest = widget.closest ?? 0;
    final double top = closest * rowHeight;
    final double bottom = top + rowHeight;
    final double end = math.max(0, widget.words.length * rowHeight - height);
    final double needed = math.max(0, bottom - height);
    final int before = context.design.layout.predictiveBefore;
    final ScrollController scroll = _scroll ??= ScrollController(
      initialScrollOffset: math.min(
        end,
        math.max(needed, math.max(0, closest - before) * rowHeight),
      ),
    );
    final double? oldHeight = _height;
    final double? oldRow = _rowHeight;
    if (oldHeight != null &&
        oldRow != null &&
        scroll.hasClients &&
        (height < oldHeight || rowHeight != oldRow)) {
      // Read now: the coming layout may already cut the offset short.
      final double first = scroll.offset / oldRow;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !scroll.hasClients) {
          return;
        }
        // The same word stays on top when the rows change height.
        final bool inView =
            first <= closest && closest + 1 <= first + oldHeight / oldRow;
        final double same = first * rowHeight;
        final double to = math.min(
          inView ? math.max(same, needed) : same,
          scroll.position.maxScrollExtent,
        );
        if (to != scroll.offset) {
          scroll.jumpTo(to);
        }
      });
    }
    _rowHeight = rowHeight;
    _height = height;
    return scroll;
  }

  @override
  Widget build(BuildContext context) {
    final List<Entry> words = widget.words;
    final design = context.design;
    final styles = context.styles;
    // Larger entry text (Design Panel, iPad text size) makes taller rows.
    final double rowHeight = math.max(
      design.sizes.predictionRowHeight,
      MediaQuery.textScalerOf(context).scale(styles.entryBody.fontSize!) *
          styles.entryBody.height!,
    );
    final EdgeInsets inset = EdgeInsets.symmetric(
      horizontal: design.spacing.familyBoxPadding,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: inset.copyWith(top: design.spacing.sectionHeadingGap),
          child: Text(
            widget.heading,
            style: styles.notice,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Flexible(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints box) =>
                ListView.builder(
                  controller: _controllerFor(box.maxHeight, rowHeight),
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemExtent: rowHeight,
                  itemCount: words.length,
                  itemBuilder: (BuildContext context, int i) => Semantics(
                    button: true,
                    child: Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        key: widget.itemKey(words[i].id),
                        onTap: () => context.read<SearchCubit>().open(words[i]),
                        child: Padding(
                          padding: inset,
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              words[i].displayTitle,
                              style: i == widget.closest
                                  ? styles.entryHeadword
                                  : styles.entryBody,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
          ),
        ),
      ],
    );
  }
}
