import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/features/colour/domain/swatches.dart';

@immutable
class ColourState {
  const ColourState({
    this.query = '',
    this.unknown = false,
    this.rows = const <SwatchRow>[],
    this.picks = const <int>[],
  });

  final String query;

  /// The last search was not a colour.
  final bool unknown;

  /// Level 1, then one "narrow colour" row per pick, up to [kSwatchLevels].
  final List<SwatchRow> rows;

  /// The swatch picked in each row, from the top.
  final List<int> picks;

  /// The colour shown in the five result swatches.
  Rgb? get selection =>
      picks.isEmpty ? null : rows[picks.length - 1].swatches[picks.last];
}

class ColourCubit extends Cubit<ColourState> {
  ColourCubit() : super(const ColourState());

  void search(String text) {
    if (text.trim().isEmpty) {
      emit(const ColourState());
      return;
    }
    final ColourSeed? seed = parseColour(text);
    emit(
      seed == null
          ? ColourState(query: text, unknown: true)
          : ColourState(query: text, rows: <SwatchRow>[SwatchRow.first(seed)]),
    );
  }

  /// Picking again in an earlier row starts afresh from there.
  void pick(int level, int index) {
    final List<SwatchRow> kept = state.rows.sublist(0, level + 1);
    emit(
      ColourState(
        query: state.query,
        rows: <SwatchRow>[
          ...kept,
          if (kept.length < kSwatchLevels) _next(kept, index),
        ],
        picks: <int>[...state.picks.take(level), index],
      ),
    );
  }

  static SwatchRow _next(List<SwatchRow> kept, int index) {
    final double? gap = kFineGaps[kept.length + 1];
    return gap == null
        ? kept.last.narrow(index)
        : SwatchRow.fine(kept.last.swatches[index], gap);
  }

  /// His "endless cycle": the chosen colour becomes the first bubble's.
  void reuse() {
    final Rgb? chosen = state.selection;
    if (chosen != null) {
      search(chosen.hex);
    }
  }
}
