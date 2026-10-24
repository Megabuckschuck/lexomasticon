import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/trail/trail_cubit.dart';

/// Return to Root: jumps back to the first word of the trail (the word
/// searched from Home). Shown on entry pages only; greyed out when that
/// word is already on screen. Icon-only when its slot is narrow.
class RootButton extends StatelessWidget {
  const RootButton({super.key});

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final styles = context.styles;
    final trail = context.watch<TrailCubit>().state;
    final root = trail.root;
    final enabled = root != null && !trail.isAtRoot;
    final color = enabled
        ? design.colors.textSecondary
        : design.colors.navDisabled;
    return LayoutBuilder(
      builder: (context, constraints) => TextButton(
        key: UiKeys.rootButton,
        onPressed: enabled ? () => context.read<TrailCubit>().root() : null,
        child: Semantics(
          label: root == null
              ? design.copy.rootLabel
              : design.copy.rootSemanticsLine(root.displayTitle),
          excludeSemantics: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                design.rootIcon,
                size: design.sizes.homeIconSize,
                color: color,
              ),
              if (design.toggles.showHomeLabel &&
                  constraints.maxWidth >=
                      design.layout.rootLabelMinWidth) ...<Widget>[
                SizedBox(width: design.spacing.homeIconLabelGap),
                Text(
                  design.copy.rootLabel,
                  style: styles.homeLabel.copyWith(color: color),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
