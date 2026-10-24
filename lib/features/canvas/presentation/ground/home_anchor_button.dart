import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/search/search_cubit.dart';
import 'package:lexomasticon/features/trail/trail_cubit.dart';

/// The global Home anchor. Clears the search and the viewing trail,
/// dismisses the keyboard and returns to the first route. Always visible.
class HomeAnchorButton extends StatelessWidget {
  const HomeAnchorButton({super.key});

  // Callback: uses context.read only (never context.design).
  static void goHome(BuildContext context) {
    FocusManager.instance.primaryFocus?.unfocus();
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    context.read<SearchCubit>().reset();
    context.read<TrailCubit>().clear();
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final styles = context.styles;
    return TextButton(
      key: UiKeys.homeAnchor,
      onPressed: () => goHome(context),
      // The button node carries the tap action; this label replaces the
      // icon + text so VoiceOver reads "Return home, button".
      child: Semantics(
        label: design.copy.homeSemanticsLabel,
        excludeSemantics: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              design.homeIcon,
              size: design.sizes.homeIconSize,
              color: design.colors.textSecondary,
            ),
            if (design.toggles.showHomeLabel) ...<Widget>[
              SizedBox(width: design.spacing.homeIconLabelGap),
              Text(design.copy.homeLabel, style: styles.homeLabel),
            ],
          ],
        ),
      ),
    );
  }
}
