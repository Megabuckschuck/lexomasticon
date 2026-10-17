import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// One searched or tapped word and when it was last used.
@immutable
class RecentWord {
  const RecentWord(this.word, this.at);

  final String word;
  final DateTime at;

  @override
  bool operator ==(Object other) =>
      other is RecentWord && other.word == word && other.at == at;

  @override
  int get hashCode => Object.hash(word, at);
}

typedef RecentWordsSaver = Future<void> Function(List<RecentWord> words);

/// The Recent Words trail: newest first, no repeats (ignoring case), at most
/// [maxWords], and each word drops off [lifetime] after it was last used.
class RecentWordsCubit extends Cubit<List<RecentWord>> {
  RecentWordsCubit({
    List<RecentWord> initial = const <RecentWord>[],
    RecentWordsSaver? save,
    DateTime Function()? clock,
  }) : _save = save,
       _now = clock ?? DateTime.now,
       super(_live(initial, (clock ?? DateTime.now)()));

  static const int maxWords = 10;
  static const Duration lifetime = Duration(hours: 24);

  final RecentWordsSaver? _save;
  final DateTime Function() _now;

  /// Logs [word] at the top of the trail, moving it up if already there.
  void record(String word) {
    final String trimmed = word.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final String key = trimmed.toLowerCase();
    final DateTime now = _now();
    _update(
      _live(<RecentWord>[
        RecentWord(trimmed, now),
        ...state.where((w) => w.word.toLowerCase() != key),
      ], now),
    );
  }

  /// Drops expired words. Called whenever the dropdown opens.
  void refresh() {
    final List<RecentWord> live = _live(state, _now());
    if (live.length != state.length) {
      _update(live);
    }
  }

  void _update(List<RecentWord> words) {
    emit(words);
    _save?.call(words);
  }

  static List<RecentWord> _live(List<RecentWord> words, DateTime now) => words
      .where((w) => now.difference(w.at) < lifetime)
      .take(maxWords)
      .toList(growable: false);
}
