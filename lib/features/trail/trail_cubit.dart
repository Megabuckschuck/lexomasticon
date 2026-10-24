import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/features/corpus/domain/entry.dart';

/// The words opened since leaving Home, oldest first, and which one is on
/// screen. Back and forward move [index]; opening a new word drops anything
/// ahead of it, like a browser.
@immutable
class TrailState {
  const TrailState({this.entries = const <Entry>[], this.index = -1});

  final List<Entry> entries;

  /// The entry on screen; -1 when the trail is empty (on Home).
  final int index;

  Entry? get current => index < 0 ? null : entries[index];

  /// The word the trail started from (Return to Root).
  Entry? get root => entries.isEmpty ? null : entries.first;

  bool get canGoBack => index > 0;
  bool get canGoForward => index >= 0 && index < entries.length - 1;
  bool get isAtRoot => index == 0;

  @override
  bool operator ==(Object other) =>
      other is TrailState &&
      other.index == index &&
      listEquals(other.entries, entries);

  @override
  int get hashCode => Object.hash(index, Object.hashAll(entries));
}

/// Holds the viewing trail behind the `< X >` bar and Return to Root.
class TrailCubit extends Cubit<TrailState> {
  TrailCubit() : super(const TrailState());

  /// A fresh trail starting at [entry] (a word opened from Home).
  void start(Entry entry) =>
      emit(TrailState(entries: <Entry>[entry], index: 0));

  /// Opens [entry] after the current one. Re-opening the current entry
  /// changes nothing.
  void visit(Entry entry) {
    if (state.current?.id == entry.id) {
      return;
    }
    if (state.index < 0) {
      start(entry);
      return;
    }
    emit(
      TrailState(
        entries: <Entry>[...state.entries.take(state.index + 1), entry],
        index: state.index + 1,
      ),
    );
  }

  void back() {
    if (state.canGoBack) {
      emit(TrailState(entries: state.entries, index: state.index - 1));
    }
  }

  void forward() {
    if (state.canGoForward) {
      emit(TrailState(entries: state.entries, index: state.index + 1));
    }
  }

  /// Jumps back to the first word. The words after it stay reachable with
  /// forward.
  void root() {
    if (state.index > 0) {
      emit(TrailState(entries: state.entries, index: 0));
    }
  }

  /// Home: the trail ends.
  void clear() => emit(const TrailState());
}
