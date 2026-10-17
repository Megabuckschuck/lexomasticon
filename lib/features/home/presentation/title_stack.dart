import 'package:flutter/material.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/design_panel/presentation/design_panel.dart';

/// L E X O M A S T I C O N, with the tagline directly beneath it.
///
/// Tracking is real letter spacing (not inserted spaces). The engine spreads
/// it half before and half after each glyph, so the word is already centred
/// with no compensating padding. The FittedBox shrinks the title only when it
/// is wider than its box (portrait / narrow windows). A long-press on the
/// title opens the hidden Design Panel.
class TitleStack extends StatelessWidget {
  const TitleStack({super.key, required this.stageWidth});

  final double stageWidth;

  // Trims the line-height leading above the first line and below the last,
  // so the title and tagline sit flush ("umbilical").
  static const TextHeightBehavior _flush = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final styles = context.styles;
    final copy = design.copy;
    final title = design.typography.titleUppercase
        ? copy.title.toUpperCase()
        : copy.title;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Semantics(
          container: true,
          header: true,
          label: copy.titleSemanticsLabel,
          excludeSemantics: true,
          child: GestureDetector(
            onLongPress: () => showDesignPanel(context),
            child: SizedBox(
              key: UiKeys.title,
              width: design.titleBoxWidthFor(stageWidth),
              // Center(heightFactor: 1) hands the FittedBox loose constraints.
              // Directly under the fixed-width SizedBox, a title narrower than
              // its box would be stretched to the box width with its aspect
              // ratio kept, inflating the height and opening a gap above the
              // tagline.
              child: Center(
                heightFactor: 1,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    style: styles.title,
                    textHeightBehavior: _flush,
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: design.spacing.titleTaglineGap),
        Text(
          copy.tagline,
          key: UiKeys.tagline,
          textAlign: TextAlign.center,
          style: styles.tagline,
          textHeightBehavior: _flush,
        ),
      ],
    );
  }
}
