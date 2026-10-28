import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/recent_words/recent_words_cubit.dart';
import 'package:lexomasticon/features/search/search_cubit.dart';

/// The history button beside Home. Opens a menu of the recent words above
/// the button (shifted right, clear of Home); tapping one reruns it exactly
/// like a typed search.
class RecentWordsButton extends StatelessWidget {
  const RecentWordsButton({super.key});

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final styles = context.styles;
    final words = context.watch<RecentWordsCubit>().state;
    return MenuAnchor(
      key: UiKeys.recentWordsButton,
      alignmentOffset: Offset(
        design.sizes.recentMenuShiftX,
        -design.sizes.recentMenuLift,
      ),
      menuChildren: <Widget>[
        Padding(
          padding: EdgeInsets.all(design.spacing.familyBoxPadding),
          child: Text(
            words.isEmpty
                ? design.copy.recentWordsEmpty
                : design.copy.recentWordsLabel,
            style: styles.entryMeta.copyWith(
              fontWeight: design.typography.entryHeadwordFontWeight,
            ),
          ),
        ),
        if (words.isNotEmpty) const Divider(),
        for (final recent in words)
          MenuItemButton(
            key: UiKeys.recentWord(recent.word),
            onPressed: () => context.read<SearchCubit>().search(recent.word),
            style: MenuItemButton.styleFrom(
              minimumSize: Size(0, design.sizes.recentItemHeight),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(fixCase(recent.word), style: styles.entryBody),
          ),
      ],
      builder: (context, controller, _) => IconButton(
        tooltip: design.copy.recentWordsLabel,
        icon: Icon(
          design.recentWordsIcon,
          size: design.sizes.homeIconSize,
          color: design.colors.textSecondary,
        ),
        onPressed: () {
          if (controller.isOpen) {
            controller.close();
          } else {
            context.read<RecentWordsCubit>().refresh();
            controller.open();
          }
        },
      ),
    );
  }
}
