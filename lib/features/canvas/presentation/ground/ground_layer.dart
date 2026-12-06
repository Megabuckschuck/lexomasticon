import 'package:flutter/material.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/core/design/tokens_metrics.dart';
import 'package:lexomasticon/features/canvas/presentation/ground/entry_counter_label.dart';
import 'package:lexomasticon/features/canvas/presentation/ground/home_anchor_button.dart';
import 'package:lexomasticon/features/recent_words/presentation/recent_words_button.dart';

/// The bottom margin: the always-present Home anchor (with Recent Words
/// beside it) and the entry counter.
///
/// A Row with two flexible sides keeps Home centred (or at the start) and
/// the counter right-aligned without the two ever overlapping.
class GroundLayer extends StatelessWidget {
  const GroundLayer({super.key, this.showRecentWords = true});

  /// Side pages (Poetry Corner) hide Recent History: picking a word there
  /// would move the word trail behind the open page.
  final bool showRecentWords;

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final spacing = design.spacing;
    final homeAtStart =
        design.layout.homeAnchorAlignment == HomeAnchorAlignment.start;
    // Home with the Recent Words button beside it, kept as one unit.
    final home = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const HomeAnchorButton(),
        if (showRecentWords) const RecentWordsButton(),
      ],
    );
    return SafeArea(
      key: UiKeys.groundLayer,
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          left: spacing.groundHorizontal,
          right: spacing.groundHorizontal,
          bottom: spacing.groundBottom,
        ),
        child: SizedBox(
          height: design.sizes.groundHeight,
          child: Row(
            children: <Widget>[
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: homeAtStart ? home : null,
                ),
              ),
              if (!homeAtStart) home,
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: design.toggles.showEntryCounter
                      ? const EntryCounterLabel()
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
