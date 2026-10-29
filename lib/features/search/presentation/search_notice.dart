import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/corpus/corpus_cubit.dart';
import 'package:lexomasticon/features/search/search_cubit.dart';

/// The line under the search bubble: "No entry for …" with suggested words
/// after a miss, or a note when the library couldn't be loaded.
class SearchNotice extends StatelessWidget {
  const SearchNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final reserved = design.layout.reserveNoticeSpace
        ? design.noticeReservedHeight
        : 0.0;
    final failed = context.watch<CorpusCubit>().state is CorpusFailed;
    return Padding(
      padding: EdgeInsets.only(top: design.spacing.searchToNoticeGap),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: reserved),
        child: BlocBuilder<SearchCubit, SearchState>(
          builder: (context, state) {
            return AnimatedSwitcher(
              duration: design.motion.noticeFade,
              child: failed
                  ? _NoticeText(design.copy.searchLibraryUnavailable)
                  : state.status == SearchStatus.notFound
                  ? _NotFound(state)
                  : const SizedBox.shrink(),
            );
          },
        ),
      ),
    );
  }
}

class _NoticeText extends StatelessWidget {
  const _NoticeText(this.text, {this.oneLine = false});

  final String text;

  /// A pasted wall of text echoes as one ellipsised line.
  final bool oneLine;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      key: UiKeys.searchNotice,
      textAlign: TextAlign.center,
      style: context.styles.notice,
      maxLines: oneLine ? 1 : null,
      overflow: oneLine ? TextOverflow.ellipsis : null,
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound(this.state);

  final SearchState state;

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    return Column(
      key: ValueKey<SearchState>(state),
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _NoticeText(
          design.copy.notFoundLine(state.query.trim()),
          oneLine: true,
        ),
        if (state.suggestions.isNotEmpty)
          Wrap(
            alignment: WrapAlignment.center,
            spacing: design.spacing.suggestionGap,
            children: <Widget>[
              for (final entry in state.suggestions)
                TextButton(
                  key: UiKeys.suggestion(entry.id),
                  onPressed: () =>
                      context.read<SearchCubit>().search(entry.title),
                  child: Text(
                    entry.displayTitle,
                    style: context.styles.canopyLink,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
