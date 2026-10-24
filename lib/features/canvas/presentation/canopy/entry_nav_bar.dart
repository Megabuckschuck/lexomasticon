import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/canvas/presentation/ground/home_anchor_button.dart';
import 'package:lexomasticon/features/trail/trail_cubit.dart';

/// The `< X >` bar in the top corner of every page above home: `<` steps
/// back through the words viewed, X goes Home, `>` steps forward again.
/// `<` and `>` are greyed out when there is nowhere to go.
class EntryNavBar extends StatelessWidget {
  const EntryNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final copy = design.copy;
    final trail = context.watch<TrailCubit>().state;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _NavButton(
          buttonKey: UiKeys.navBack,
          icon: design.backIcon,
          label: copy.navBackSemanticsLabel,
          onPressed: trail.canGoBack
              ? () => context.read<TrailCubit>().back()
              : null,
        ),
        _NavButton(
          buttonKey: UiKeys.exitButton,
          icon: design.exitIcon,
          label: copy.exitSemanticsLabel,
          onPressed: () => HomeAnchorButton.goHome(context),
        ),
        _NavButton(
          buttonKey: UiKeys.navForward,
          icon: design.forwardIcon,
          label: copy.navForwardSemanticsLabel,
          onPressed: trail.canGoForward
              ? () => context.read<TrailCubit>().forward()
              : null,
        ),
      ],
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.buttonKey,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final Key buttonKey;
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final colors = design.colors;
    return TextButton(
      key: buttonKey,
      onPressed: onPressed,
      child: Semantics(
        label: label,
        excludeSemantics: true,
        child: Icon(
          icon,
          size: design.sizes.exitIconSize,
          color: onPressed == null ? colors.navDisabled : colors.textPrimary,
        ),
      ),
    );
  }
}
