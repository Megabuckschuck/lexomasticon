import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/canvas/presentation/ground/home_anchor_button.dart';
import 'package:lexomasticon/features/entry/presentation/entry_route.dart';
import 'package:lexomasticon/features/trail/trail_cubit.dart';

/// The `< X >` bar in the top corner of every page: `<` steps back through
/// the words viewed, X goes Home, `>` steps forward again. `<` and `>` are
/// greyed out when there is nowhere to go.
///
/// On Home ([onHome]) the bar is `< >`: `<` reopens the last word viewed,
/// `>` is greyed out and there is no X (nothing to close).
class EntryNavBar extends StatelessWidget {
  const EntryNavBar({
    super.key,
    this.onHome = false,
    this.ghost = false,
    this.exitOnly = false,
  });

  final bool onHome;

  /// Side pages (Poetry Corner): just a crimson X that goes Home.
  final bool exitOnly;

  /// An invisible, key-less copy that only takes up the bar's width.
  final bool ghost;

  // Callback: reopens the trail's current word above Home.
  static void _reopen(BuildContext context) {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(
      context,
    ).push(EntryRoute(duration: context.designRead.motion.pageTransition));
  }

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final copy = design.copy;
    if (exitOnly) {
      return _NavButton(
        buttonKey: ghost ? null : UiKeys.poetryExit,
        icon: design.exitIcon,
        label: copy.poetry.exitSemanticsLabel,
        onPressed: () => HomeAnchorButton.goHome(context),
        color: design.colors.accentCrimson,
      );
    }
    final trail = context.watch<TrailCubit>().state;
    final VoidCallback? back = onHome
        ? (trail.current != null ? () => _reopen(context) : null)
        : (trail.canGoBack ? () => context.read<TrailCubit>().back() : null);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _NavButton(
          buttonKey: ghost ? null : UiKeys.navBack,
          icon: design.backIcon,
          label: copy.navBackSemanticsLabel,
          onPressed: back,
        ),
        if (!onHome)
          _NavButton(
            buttonKey: ghost ? null : UiKeys.exitButton,
            icon: design.exitIcon,
            label: copy.exitSemanticsLabel,
            onPressed: () => HomeAnchorButton.goHome(context),
          ),
        _NavButton(
          buttonKey: ghost ? null : UiKeys.navForward,
          icon: design.forwardIcon,
          label: copy.navForwardSemanticsLabel,
          onPressed: !onHome && trail.canGoForward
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
    this.color,
  });

  final Key? buttonKey;
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  /// Overrides the enabled colour (the crimson exit X).
  final Color? color;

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
          color: onPressed == null
              ? colors.navDisabled
              : (color ?? colors.textPrimary),
        ),
      ),
    );
  }
}
