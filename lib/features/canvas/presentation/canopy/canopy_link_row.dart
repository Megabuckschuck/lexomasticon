import 'package:flutter/material.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';

/// Understated, centred link buttons. In M1 they are inert placeholders:
/// pressing one shows only the pressed overlay (no navigation, no message).
/// Their colour comes from the theme's `textButtonTheme` (textSecondary).
class CanopyLinkRow extends StatelessWidget {
  const CanopyLinkRow({super.key});

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final styles = context.styles;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: design.spacing.canopyLinkGap,
      children: <Widget>[
        for (final link in design.copy.canopyLinks)
          TextButton(
            key: UiKeys.canopyLink(link.id),
            onPressed: () {},
            child: Text(link.label, style: styles.canopyLink),
          ),
      ],
    );
  }
}
