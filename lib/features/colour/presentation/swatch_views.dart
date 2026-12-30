import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/core/design/tokens_visual.dart';
import 'package:lexomasticon/features/colour/colour_cubit.dart';
import 'package:lexomasticon/features/colour/domain/swatches.dart';

/// One scrolling row of 12 tappable swatches, light to dark.
class SwatchStrip extends StatelessWidget {
  const SwatchStrip({
    super.key,
    required this.level,
    required this.row,
    required this.picked,
  });

  final int level;
  final SwatchRow row;
  final int? picked;

  @override
  Widget build(BuildContext context) {
    final sizes = context.design.sizes;
    return SingleChildScrollView(
      key: UiKeys.colourRow(level),
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          for (final (int i, Rgb colour) in row.swatches.indexed)
            Semantics(
              button: true,
              selected: i == picked,
              child: InkWell(
                key: UiKeys.swatch(level, i),
                onTap: () => context.read<ColourCubit>().pick(level, i),
                child: SwatchBlock(
                  colour: colour,
                  width: sizes.swatchWidth,
                  height: sizes.swatchHeight,
                  picked: i == picked,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The chosen colour in five swatches, twice the size of a row's.
class ResultStrip extends StatelessWidget {
  const ResultStrip({super.key, required this.selection});

  final Rgb selection;

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final copy = design.copy.colour;
    final double width = design.sizes.swatchWidth + design.sizes.swatchWidth;
    final double height = design.sizes.swatchHeight + design.sizes.swatchHeight;
    return SingleChildScrollView(
      key: UiKeys.colourResult,
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (final (String label, Rgb colour, bool glossy)
              in <(String, Rgb, bool)>[
                (copy.reverse, selection.reverse, false),
                (copy.selection, selection, false),
                (copy.dark, selection.darkHue, false),
                (copy.light, selection.lightHue, false),
                (copy.glossy, selection, true),
              ])
            SwatchBlock(
              key: UiKeys.resultSwatch(label),
              colour: colour,
              width: width,
              height: height,
              label: label,
              sample: selection.inkOn(colour),
              glossy: glossy,
            ),
        ],
      ),
    );
  }
}

/// A block of colour with its hexcode and RGB code underneath.
class SwatchBlock extends StatelessWidget {
  const SwatchBlock({
    super.key,
    required this.colour,
    required this.width,
    required this.height,
    this.label,
    this.sample,
    this.picked = false,
    this.glossy = false,
  });

  final Rgb colour;

  /// The painted block; the gap around it comes on top.
  final double width;
  final double height;
  final String? label;

  /// Colour of the sample letters on the block.
  final Rgb? sample;
  final bool picked;
  final bool glossy;

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final styles = context.styles;
    final String? name = label;
    final Rgb? letters = sample;
    final double hairline = design.sizes.familyBoxBorderWidth;
    final double outline = design.sizes.extrasCardEdgeWidth;
    final BorderRadius corners = BorderRadius.circular(
      design.sizes.familyBoxCornerRadius,
    );
    return SizedBox(
      width:
          width + design.spacing.suggestionGap + design.spacing.suggestionGap,
      child: Padding(
        padding: EdgeInsets.all(design.spacing.suggestionGap),
        child: Column(
          children: <Widget>[
            Container(
              key: UiKeys.swatchColour,
              height: height,
              decoration: BoxDecoration(
                color: design.colors.swatch(colour.argb),
                borderRadius: corners,
                // Dark inside the picked outline, so it shows on pale swatches.
                border: Border.all(
                  color: picked
                      ? design.colors.background
                      : design.colors.border,
                  width: picked ? outline + outline : hairline,
                ),
              ),
              foregroundDecoration: picked
                  ? BoxDecoration(
                      border: Border.all(
                        color: design.colors.textPrimary,
                        width: outline,
                      ),
                      borderRadius: corners,
                    )
                  : null,
              // The gloss lies under the letters, so they stay readable.
              child: letters == null
                  ? null
                  : Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: glossy ? design.colors.glossGradient : null,
                        borderRadius: corners,
                      ),
                      child: ExcludeSemantics(
                        child: FractionallySizedBox(
                          widthFactor: ColorTokens.sampleWidth,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              design.copy.colour.sample,
                              style: styles.sectionHeading.copyWith(
                                color: design.colors.swatch(letters.argb),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
            if (name != null) ...<Widget>[
              Text(
                name,
                style: styles.notice.copyWith(color: design.colors.textPrimary),
              ),
              Text(colour.name, style: styles.sectionHeading),
            ],
            for (final String code in <String>[colour.hex, colour.code])
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(code, style: styles.swatchCode, maxLines: 1),
              ),
          ],
        ),
      ),
    );
  }
}
