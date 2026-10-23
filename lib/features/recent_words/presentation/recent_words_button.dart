import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/core/design/design_text_styles.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/recent_words/recent_words_cubit.dart';
import 'package:lexomasticon/features/search/search_cubit.dart';

/// The history button beside Home. Opens a dropdown of the recent words;
/// tapping one reruns it exactly like a typed search.
class RecentWordsButton extends StatelessWidget {
  const RecentWordsButton({super.key});

  // Callback: built when the menu opens, so it reads (never watches).
  static List<PopupMenuEntry<String>> _items(BuildContext context) {
    final design = context.designRead;
    final cubit = context.read<RecentWordsCubit>()..refresh();
    if (cubit.state.isEmpty) {
      return <PopupMenuEntry<String>>[
        PopupMenuItem<String>(
          enabled: false,
          child: Text(design.copy.recentWordsEmpty),
        ),
      ];
    }
    final styles = DesignTextStyles(design);
    return <PopupMenuEntry<String>>[
      PopupMenuItem<String>(
        enabled: false,
        child: Text(
          design.copy.recentWordsLabel,
          style: styles.entryMeta.copyWith(
            fontWeight: design.typography.entryHeadwordFontWeight,
          ),
        ),
      ),
      const PopupMenuDivider(),
      for (final recent in cubit.state)
        PopupMenuItem<String>(
          key: UiKeys.recentWord(recent.word),
          value: recent.word,
          child: Text(fixCase(recent.word), style: styles.entryBody),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    return PopupMenuButton<String>(
      key: UiKeys.recentWordsButton,
      tooltip: design.copy.recentWordsLabel,
      icon: Icon(
        design.recentWordsIcon,
        size: design.sizes.homeIconSize,
        color: design.colors.textSecondary,
      ),
      itemBuilder: _items,
      onSelected: (word) => context.read<SearchCubit>().search(word),
    );
  }
}
