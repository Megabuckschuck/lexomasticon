import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/core/design/app_theme.dart';
import 'package:lexomasticon/core/design/design_config.dart';
import 'package:lexomasticon/core/design/design_config_cubit.dart';
import 'package:lexomasticon/features/corpus/corpus_cubit.dart';
import 'package:lexomasticon/features/corpus/corpus_importer.dart';
import 'package:lexomasticon/features/entries/entry_count_repository.dart';
import 'package:lexomasticon/features/entries/entry_counter_cubit.dart';
import 'package:lexomasticon/features/extras/extra_pages.dart';
import 'package:lexomasticon/features/extras/web_extra_view.dart';
import 'package:lexomasticon/features/home/presentation/home_page.dart';
import 'package:lexomasticon/features/images/image_search.dart';
import 'package:lexomasticon/features/poetry/everyday_words.dart';
import 'package:lexomasticon/features/poetry/poem_writer.dart';
import 'package:lexomasticon/features/recent_words/recent_words_cubit.dart';
import 'package:lexomasticon/features/search/search_cubit.dart';
import 'package:lexomasticon/features/trail/trail_cubit.dart';

/// Root widget: provides the cubits and rebuilds [MaterialApp] (and its
/// theme) whenever the design config is replaced.
class LexomasticonApp extends StatelessWidget {
  const LexomasticonApp({
    super.key,
    required this.initialConfig,
    required this.corpus,
    required this.entryCountRepository,
    this.designEdits = const <String, Object?>{},
    this.saveDesignEdits,
    this.recentWords = const <RecentWord>[],
    this.saveRecentWords,
    this.importer,
    this.imageKey,
    this.imageSearch = BraveImageSearch.new,
    this.poemWriter = const NoPoemWriter(),
    this.extraViewer = webExtraViewer,
    this.everydayWords = const EverydayWords(<String>[]),
  });

  /// Shows one of his offline Extras pages; tests pass a fake.
  final ExtraViewer extraViewer;

  /// Poetry Corner's everyday seed suggestions.
  final EverydayWords everydayWords;

  /// Poetry Corner's on-device model; tests pass a fake.
  final PoemWriter poemWriter;

  /// Adds entry files picked on the iPad. Null hides "Add words".
  final CorpusImporter? importer;

  /// The Brave key bundled at build time; null or empty hides pictures.
  final String? imageKey;

  /// Builds the image search for a key; replaced in tests.
  final ImageSearch Function(String key) imageSearch;

  /// Read once, when the cubit is created; later changes go through
  /// `DesignConfigCubit.replace`.
  final DesignConfig initialConfig;

  /// The word library. Its owner starts `load()`; the app only reads it.
  final CorpusCubit corpus;
  final EntryCountRepository entryCountRepository;

  /// Design Panel changes saved on the device, applied over [initialConfig].
  final Map<String, Object?> designEdits;
  final DesignEditsSaver? saveDesignEdits;

  /// The saved Recent Words trail, loaded at start-up.
  final List<RecentWord> recentWords;
  final RecentWordsSaver? saveRecentWords;

  @override
  Widget build(BuildContext context) {
    final String? key = imageKey;
    return MultiBlocProvider(
      providers: [
        BlocProvider<DesignConfigCubit>(
          create: (_) => DesignConfigCubit(
            initialConfig,
            edits: designEdits,
            save: saveDesignEdits,
          ),
        ),
        BlocProvider<CorpusCubit>.value(value: corpus),
        RepositoryProvider<CorpusImporter?>.value(value: importer),
        RepositoryProvider<ImageSearch?>.value(
          value: key == null || key.isEmpty ? null : imageSearch(key),
        ),
        RepositoryProvider<PoemWriter>.value(value: poemWriter),
        RepositoryProvider<ExtraViewer>.value(value: extraViewer),
        RepositoryProvider<EverydayWords>.value(value: everydayWords),
        BlocProvider<RecentWordsCubit>(
          create: (context) => RecentWordsCubit(
            initial: recentWords,
            save: saveRecentWords,
            limit: () =>
                context.read<DesignConfigCubit>().state.layout.recentWordsMax,
          ),
        ),
        BlocProvider<SearchCubit>(
          create: (context) => SearchCubit(
            corpus: () => corpus.ready,
            suggestionLimit: () =>
                context.read<DesignConfigCubit>().state.layout.suggestionLimit,
            predict: () {
              final layout = context.read<DesignConfigCubit>().state.layout;
              return (
                from: layout.predictiveFrom,
                count: layout.predictiveCount,
                before: layout.predictiveBefore,
                meanings: layout.predictiveMeanings,
              );
            },
            isEverydayWord: everydayWords.containsForm,
            onSearch: context.read<RecentWordsCubit>().record,
          ),
        ),
        BlocProvider<TrailCubit>(create: (_) => TrailCubit()),
        BlocProvider<EntryCounterCubit>(
          create: (_) {
            final cubit = EntryCounterCubit(entryCountRepository);
            unawaited(cubit.load());
            return cubit;
          },
        ),
      ],
      child: BlocBuilder<DesignConfigCubit, DesignConfig>(
        builder: (context, design) {
          return MaterialApp(
            title: design.copy.appTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.from(design),
            builder: (context, child) => MediaQuery.withClampedTextScaling(
              maxScaleFactor: design.layout.maxTextScale,
              child: child ?? const SizedBox.shrink(),
            ),
            home: const HomePage(),
          );
        },
      ),
    );
  }
}
