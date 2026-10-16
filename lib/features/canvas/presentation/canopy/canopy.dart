import 'package:flutter/material.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/canvas/presentation/canopy/canopy_link_row.dart';
import 'package:lexomasticon/features/canvas/presentation/canopy/flavour_text.dart';

/// The top margin: centred link buttons and the switchable flavour text.
class Canopy extends StatelessWidget {
  const Canopy({super.key});

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final spacing = design.spacing;
    final toggles = design.toggles;
    return SafeArea(
      key: UiKeys.canopy,
      bottom: false,
      child: Padding(
        padding: EdgeInsets.only(
          top: spacing.canopyTop,
          left: spacing.screenHorizontal,
          right: spacing.screenHorizontal,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (toggles.showCanopyLinks) const CanopyLinkRow(),
            if (toggles.showFlavourText) ...<Widget>[
              SizedBox(height: spacing.canopyFlavourGap),
              const FlavourText(),
            ],
          ],
        ),
      ),
    );
  }
}
