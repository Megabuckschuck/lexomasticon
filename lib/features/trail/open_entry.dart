import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/core/design/design_text_styles.dart';
import 'package:lexomasticon/features/corpus/corpus_cubit.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/recent_words/recent_words_cubit.dart';
import 'package:lexomasticon/features/trail/trail_cubit.dart';

/// Following links from an entry page.
extension OpenEntry on BuildContext {
  /// The library entry a link points to, or null when the word has no file
  /// yet (or the library isn't loaded). Rebuilds when the library loads.
  Entry? watchLinkTarget(LinkRef link) => switch (watch<CorpusCubit>().state) {
    CorpusReady(:final index) => index.lookup(link.target),
    _ => null,
  };

  /// A tapped link: opens [entry] straight into The Works (or its Surface
  /// when it is Surface-only), on the trail and in Recent History.
  void openLinked(Entry entry) {
    read<RecentWordsCubit>().record(entry.displayTitle);
    read<TrailCubit>().visit(entry, works: !entry.isSurfaceOnly);
  }

  /// A tapped link to a word with no file: a short notice, nothing else.
  void showLinkUnavailable(String word) =>
      showNote(designRead.copy.linkUnavailableLine(word));

  /// One line above the Ground Layer that goes away by itself.
  void showNote(String line) {
    final design = designRead;
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            line,
            textAlign: TextAlign.center,
            style: DesignTextStyles(
              design,
            ).notice.copyWith(color: design.colors.textPrimary),
          ),
          duration: design.motion.linkNotice,
          behavior: SnackBarBehavior.floating,
          // Above the Ground Layer, so Home and Recent History stay usable.
          margin: EdgeInsets.fromLTRB(
            design.spacing.screenHorizontal,
            0,
            design.spacing.screenHorizontal,
            design.sizes.groundHeight + design.spacing.groundBottom,
          ),
          backgroundColor: design.colors.surface,
        ),
      );
  }
}
