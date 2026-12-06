import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/canvas/presentation/canopy/canopy.dart';
import 'package:lexomasticon/features/canvas/presentation/ground/ground_layer.dart';

/// The page shell: Canopy on top, [body] in the middle, Ground Layer at the
/// bottom. Every page (home now, entry pages in M2/M3) is built inside it,
/// which keeps the Home anchor omnipresent by construction.
class MasterCanvas extends StatelessWidget {
  const MasterCanvas({
    super.key,
    required this.body,
    this.nav = CanopyNav.trail,
  });

  final Widget body;

  /// The corner bar: `< X >` (default) or a single exit X.
  final CanopyNav nav;

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: design.colors.background,
        // The body, including the Ground Layer, shrinks to sit above the
        // software keyboard; the centre stage scrolls if it can't fit.
        resizeToAvoidBottomInset: true,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Canopy(nav: nav),
            Expanded(child: body),
            GroundLayer(showRecentWords: nav == CanopyNav.trail),
          ],
        ),
      ),
    );
  }
}
