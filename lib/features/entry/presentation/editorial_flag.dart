import 'package:flutter/material.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';

/// The Drought Flag: an "Editorial Flag" badge over placeholder [text],
/// shown wherever a definition or section has nothing written yet.
class EditorialFlag extends StatelessWidget {
  const EditorialFlag({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final styles = context.styles;
    final spacing = design.spacing;
    return Column(
      key: UiKeys.editorialFlag,
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(
              color: design.accentColor,
              width: design.sizes.familyBoxBorderWidth,
            ),
            borderRadius: BorderRadius.circular(
              design.sizes.familyBoxCornerRadius,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: spacing.buttonPaddingH,
              vertical: spacing.suggestionGap,
            ),
            child: Text(
              design.copy.editorialFlagLabel,
              style: styles.editorialFlag,
            ),
          ),
        ),
        SizedBox(height: spacing.entryTitleGap),
        Text(text, style: styles.entryMissing),
      ],
    );
  }
}
