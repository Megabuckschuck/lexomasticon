import 'package:flutter/material.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/canvas/presentation/canopy/canopy_link_row.dart';
import 'package:lexomasticon/features/canvas/presentation/canopy/entry_nav_bar.dart';
import 'package:lexomasticon/features/canvas/presentation/canopy/flavour_text.dart';

/// The top margin: centred link buttons, the switchable flavour text and
/// the `< X >` bar in the corner (on Home without the X).
/// Which corner bar a page shows. `exitOnly` is for side pages such as
/// Poetry Corner: one crimson X, no `<` `>`, so the word trail can't move
/// while the page is open.
enum CanopyNav { trail, exitOnly }

class Canopy extends StatelessWidget {
  const Canopy({super.key, this.nav = CanopyNav.trail});

  final CanopyNav nav;

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final spacing = design.spacing;
    final toggles = design.toggles;
    final onHome = !(ModalRoute.of(context)?.canPop ?? false);
    return SafeArea(
      key: UiKeys.canopy,
      bottom: false,
      child: Padding(
        padding: EdgeInsets.only(
          top: spacing.canopyTop,
          left: spacing.screenHorizontal,
          right: spacing.screenHorizontal,
        ),
        // The bar sits on the right and an invisible twin on the left, so
        // the links and flavour text stay centred and never run under it.
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Visibility(
              visible: false,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: EntryNavBar(
                onHome: onHome,
                ghost: true,
                exitOnly: nav == CanopyNav.exitOnly,
              ),
            ),
            Expanded(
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
            EntryNavBar(onHome: onHome, exitOnly: nav == CanopyNav.exitOnly),
          ],
        ),
      ),
    );
  }
}
