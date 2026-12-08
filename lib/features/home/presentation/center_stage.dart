import 'package:flutter/material.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/home/presentation/home_page.dart';
import 'package:lexomasticon/features/home/presentation/title_stack.dart';
import 'package:lexomasticon/features/search/presentation/search_bubble.dart';
import 'package:lexomasticon/features/search/presentation/search_notice.dart';

/// The centre block: title stack, double-space gap, search bubble, notice.
///
/// Widths come from the formulas on DesignConfig (stage, bubble, title box).
/// The block sits at an orientation-dependent vertical bias and scrolls only
/// when it cannot fit (tall keyboard, large Dynamic Type, small window).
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
    final bias = design.centerStageBias(isLandscape: isLandscape);
    return LayoutBuilder(
      key: UiKeys.centerStage,
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Align(
              alignment: Alignment(0, bias),
              child: SizedBox(
                width: stageWidth,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    TitleStack(stageWidth: stageWidth),
                    SizedBox(height: design.headerToSearchGap),
                    SearchBubble(width: design.bubbleWidthFor(stageWidth)),
                    const SearchNotice(),
                    Wrap(
                      alignment: WrapAlignment.center,
                      children: <Widget>[
                        TextButton(
                          key: UiKeys.poetryButton,
                          onPressed: () => HomePage.openPoetryCorner(context),
                          child: Text(
                            design.copy.poetry.buttonLabel,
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
    );
  }
}
