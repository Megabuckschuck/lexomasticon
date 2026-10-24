import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/features/corpus/corpus_cubit.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/recent_words/recent_words_cubit.dart';
import 'package:lexomasticon/features/trail/trail_cubit.dart';

/// Following links from an entry page.
extension OpenEntry on BuildContext {
  /// The library entry a wiki-link points to, or null when the word has no
  /// file yet (or the library isn't loaded). Rebuilds when the library loads.
  Entry? watchLinkTarget(LinkRef link) => switch (watch<CorpusCubit>().state) {
    CorpusReady(:final index) => index.lookup(link.target),
    _ => null,
  };

  /// Opens [entry] on the current entry page: it joins the viewing trail
  /// and Recent History.
  void openEntry(Entry entry) {
    read<RecentWordsCubit>().record(entry.displayTitle);
    read<TrailCubit>().visit(entry);
  }
}
