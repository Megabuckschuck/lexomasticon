import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/search/search_cubit.dart';

/// TEMPORARY (M1 only): the short note shown after a word is submitted,
/// saying word search arrives in Milestone 2. Removed when M2 lands.
class SearchPendingNotice extends StatelessWidget {
  const SearchPendingNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final styles = context.styles;
    final reserved = design.layout.reserveNoticeSpace
        ? design.noticeReservedHeight
        : 0.0;
    return Padding(
      padding: EdgeInsets.only(top: design.spacing.searchToNoticeGap),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: reserved),
        child: BlocBuilder<SearchCubit, SearchState>(
          buildWhen: (previous, current) => previous.status != current.status,
          builder: (context, state) {
            return AnimatedSwitcher(
              duration: design.motion.noticeFade,
              child: state.status == SearchStatus.pendingFeature
                  ? Text(
                      design.copy.searchPendingMessage,
                      key: UiKeys.searchNotice,
                      textAlign: TextAlign.center,
                      style: styles.notice,
                    )
                  : const SizedBox.shrink(),
            );
          },
        ),
      ),
    );
  }
}
