import 'package:flutter/material.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/core/design/tokens_metrics.dart';
import 'package:lexomasticon/features/canvas/presentation/ground/entry_counter_label.dart';
import 'package:lexomasticon/features/canvas/presentation/ground/home_anchor_button.dart';
import 'package:lexomasticon/features/canvas/presentation/ground/root_button.dart';
import 'package:lexomasticon/features/recent_words/presentation/recent_words_button.dart';

/// The bottom margin: the always-present Home anchor (with Recent Words
/// beside it), Return to Root on entry pages, and the entry counter.
///
/// A Row with two flexible sides keeps Home centred (or at the start) and
/// the counter right-aligned without the two ever overlapping.
class GroundLayer extends StatelessWidget {
  const GroundLayer({super.key});

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final spacing = design.spacing;
    final homeAtStart =
        design.layout.homeAnchorAlignment == HomeAnchorAlignment.start;
    final onEntryPage = ModalRoute.of(context)?.canPop ?? false;
    // Home with the Recent Words button beside it, kept as one unit. With
    // Home at the start, Return to Root follows it; centred, Root sits just
    // left of it so Home stays in the middle.
    final home = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const HomeAnchorButton(),
        const RecentWordsButton(),
        if (onEntryPage && homeAtStart) const RootButton(),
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
                  alignment: homeAtStart
                      ? Alignment.centerLeft
                      : Alignment.centerRight,
                  child: homeAtStart
                      ? home
                      : onEntryPage
                      ? const RootButton()
                      : null,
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
