import 'package:flutter/material.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/canvas/presentation/ground/home_anchor_button.dart';

/// The X in the top corner of every page above home. Does what Home does.
class ExitButton extends StatelessWidget {
  const ExitButton({super.key});

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    return TextButton(
      key: UiKeys.exitButton,
      onPressed: () => HomeAnchorButton.goHome(context),
      child: Semantics(
        label: design.copy.exitSemanticsLabel,
        excludeSemantics: true,
        child: Icon(
          design.exitIcon,
          size: design.sizes.exitIconSize,
          color: design.colors.textPrimary,
        ),
      ),
    );
  }
}
