import 'package:flutter/material.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/canvas/presentation/canopy/canopy_link_row.dart';
import 'package:lexomasticon/features/canvas/presentation/canopy/entry_nav_bar.dart';
import 'package:lexomasticon/features/canvas/presentation/canopy/flavour_text.dart';

/// The top margin: centred link buttons, the switchable flavour text and,
/// on every page above home, the `< X >` bar in the corner.
class Canopy extends StatelessWidget {
  const Canopy({super.key});

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final spacing = design.spacing;
    final toggles = design.toggles;
    final canExit = ModalRoute.of(context)?.canPop ?? false;
    return SafeArea(
      key: UiKeys.canopy,
      bottom: false,
      child: Padding(
        padding: EdgeInsets.only(
          top: spacing.canopyTop,
          left: spacing.screenHorizontal,
          right: spacing.screenHorizontal,
        ),
        child: Stack(
          alignment: Alignment.topCenter,
          children: <Widget>[
            Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (toggles.showCanopyLinks) const CanopyLinkRow(),
                if (toggles.showFlavourText) ...<Widget>[
                  SizedBox(height: spacing.canopyFlavourGap),
                  const FlavourText(),
                ],
              ],
            ),
            if (canExit)
              const Align(alignment: Alignment.topRight, child: EntryNavBar()),
          ],
        ),
      ),
    );
  }
}
