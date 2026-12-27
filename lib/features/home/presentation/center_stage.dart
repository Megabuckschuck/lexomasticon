import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_config.dart';
import 'package:lexomasticon/core/design/design_config_cubit.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/corpus/corpus_cubit.dart';
import 'package:lexomasticon/features/home/presentation/home_page.dart';
import 'package:lexomasticon/features/home/presentation/title_stack.dart';
import 'package:lexomasticon/features/search/presentation/search_bubble.dart';
import 'package:lexomasticon/features/search/presentation/search_notice.dart';
import 'package:lexomasticon/features/search/presentation/search_predictions.dart';
import 'package:lexomasticon/features/search/search_cubit.dart';

/// The centre block: title stack, double-space gap, search bubble, notice.
///
/// Widths come from the formulas on DesignConfig (stage, bubble, title box).
/// The block sits at an orientation-dependent vertical bias and scrolls only
/// when it cannot fit (tall keyboard, large Dynamic Type, small window).
///
/// While the search drop-down is open the block sits at the top, the page
/// buttons make way, and on a short page (landscape keyboard) so does the
/// title: the bubble and the words always fit above the keyboard.
class CenterStage extends StatelessWidget {
  const CenterStage({super.key});

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    // The view size is the window size, so resizable iPadOS windows work;
    // the keyboard does not change it, so it can't flip the orientation.
    final size = MediaQuery.sizeOf(context);
    final isLandscape = size.width > size.height;
    final stageWidth = design.stageWidthFor(size.width);
    final bubbleWidth = design.bubbleWidthFor(stageWidth);
    final (bool predicting, bool missed) = context.select(
      (SearchCubit c) =>
          (c.state.isPredicting, c.state.status == SearchStatus.notFound),
    );
    final double bias = predicting
        ? Alignment.topCenter.y
        : design.centerStageBias(isLandscape: isLandscape);
    return MultiBlocListener(
      listeners: <BlocListener<dynamic, dynamic>>[
        BlocListener<CorpusCubit, CorpusState>(
          listenWhen: (_, CorpusState s) => s is CorpusReady,
          listener: (BuildContext context, _) =>
              context.read<SearchCubit>().refresh(),
        ),
        BlocListener<DesignConfigCubit, DesignConfig>(
          listenWhen: (DesignConfig a, DesignConfig b) => a.layout != b.layout,
          listener: (BuildContext context, _) =>
              context.read<SearchCubit>().refresh(),
        ),
      ],
      child: LayoutBuilder(
        key: UiKeys.centerStage,
        builder: (context, constraints) {
          final double height = constraints.maxHeight;
          final bool showTitle =
              !predicting || height >= design.layout.predictiveTitleMinHeight;
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: height,
                // The list takes what is left, so it never runs off the page.
                maxHeight: predicting ? height : double.infinity,
              ),
              child: Align(
                alignment: Alignment(0, bias),
                child: SizedBox(
                  width: stageWidth,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (showTitle) ...<Widget>[
                        TitleStack(stageWidth: stageWidth),
                        SizedBox(height: design.headerToSearchGap),
                      ],
                      // Keyed: keeps its text, cursor and keyboard when the
                      // title above it goes.
                      SearchBubble(key: UiKeys.searchArea, width: bubbleWidth),
                      if (!predicting)
                        const SearchNotice()
                      else if (missed)
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: design.missedNoticeMaxHeight(height),
                          ),
                          child: const SingleChildScrollView(
                            child: SearchNotice(),
                          ),
                        )
                      else
                        SizedBox(height: design.spacing.searchToNoticeGap),
                      if (predicting)
                        Flexible(
                          child: SearchPredictions(
                            width: bubbleWidth,
                            maxHeight: design.sizes.predictionsMaxHeight,
                          ),
                        )
                      else
                        Wrap(
                          alignment: WrapAlignment.center,
                          children: <Widget>[
                            TextButton(
                              key: UiKeys.poetryButton,
                              onPressed: () =>
                                  HomePage.openPoetryCorner(context),
                              child: Text(
                                design.copy.poetry.buttonLabel,
                                style: context.styles.canopyLink,
                              ),
                            ),
                            TextButton(
                              key: UiKeys.colourButton,
                              onPressed: () =>
                                  HomePage.openColourSearch(context),
                              child: Text(
                                design.copy.colour.buttonLabel,
                                style: context.styles.canopyLink,
                              ),
                            ),
                            TextButton(
                              key: UiKeys.extrasButton,
                              onPressed: () => HomePage.openExtras(context),
                              child: Text(
                                design.copy.extrasButton,
                                style: context.styles.canopyLink,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
