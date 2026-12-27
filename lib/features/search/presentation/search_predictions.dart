import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/search/search_cubit.dart';

/// The search drop-down (M8): the closest words, and beside them the entries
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
                key: ValueKey<(String, bool)>((state.query, true)),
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
                  key: ValueKey<(String, bool)>((state.query, false)),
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

/// One column: its heading stays put while the words scroll. Keyed by the
/// query, so new typing starts from the top.
class _Words extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final design = context.design;
    final styles = context.styles;
    // Larger entry text (Design Panel, iPad text size) makes taller rows.
    final double line =
        MediaQuery.textScalerOf(context).scale(styles.entryBody.fontSize!) *
        styles.entryBody.height!;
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
            heading,
            style: styles.notice,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Flexible(
          child: ListView.builder(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            itemExtent: math.max(design.sizes.predictionRowHeight, line),
            itemCount: words.length,
            itemBuilder: (BuildContext context, int i) => Semantics(
              button: true,
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  key: itemKey(words[i].id),
                  onTap: () => context.read<SearchCubit>().open(words[i]),
                  child: Padding(
                    padding: inset,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        words[i].displayTitle,
                        style: i == closest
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
      ],
    );
  }
}
