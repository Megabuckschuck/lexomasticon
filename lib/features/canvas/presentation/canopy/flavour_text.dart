import 'package:flutter/material.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';

/// The editable flavour-text line under the canopy links. Shown or hidden by
/// `toggles.showFlavourText`.
class FlavourText extends StatelessWidget {
  const FlavourText({super.key});

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    return Text(
      design.copy.flavourText,
      key: UiKeys.flavourText,
      textAlign: TextAlign.center,
      maxLines: design.layout.flavourMaxLines,
      overflow: TextOverflow.ellipsis,
      style: context.styles.flavour,
    );
  }
}
