import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/features/corpus/domain/entry.dart';

/// One word in the trail and whether it is showing The Works.
@immutable
class TrailStop {
  const TrailStop(this.entry, {this.works = false});

  final Entry entry;
  final bool works;

  @override
  bool operator ==(Object other) =>
      other is TrailStop && other.entry == entry && other.works == works;

  @override
  int get hashCode => Object.hash(entry, works);
}

/// The words opened since leaving Home, oldest first, and which one is on
/// screen. Back and forward move [index]; opening a new word drops anything
/// ahead of it, like a browser. Each stop remembers its view.
@immutable
class TrailState {
  const TrailState({this.stops = const <TrailStop>[], this.index = -1});

  final List<TrailStop> stops;

  /// The stop on screen; -1 when the trail is empty (on Home).
  final int index;

  TrailStop? get current => index < 0 ? null : stops[index];

  /// The word the trail started from.
  Entry? get root => stops.isEmpty ? null : stops.first.entry;

  bool get canGoBack => index > 0;
  bool get canGoForward => index >= 0 && index < stops.length - 1;

  @override
  bool operator ==(Object other) =>
      other is TrailState &&
      other.index == index &&
      listEquals(other.stops, stops);

  @override
  int get hashCode => Object.hash(index, Object.hashAll(stops));
}

/// Holds the viewing trail behind the `< X >` bar.
class TrailCubit extends Cubit<TrailState> {
  TrailCubit() : super(const TrailState());

  /// A fresh trail starting at [entry] (a word opened from Home).
  void start(Entry entry, {bool works = false}) => emit(
    TrailState(stops: <TrailStop>[TrailStop(entry, works: works)], index: 0),
  );

  /// Opens [entry] after the current stop. Re-opening the entry on screen
  /// is not a new step; it only shows the asked-for view.
  void visit(Entry entry, {bool works = false}) {
    final TrailStop? current = state.current;
    if (current?.entry.id == entry.id) {
      if (current!.works != works) {
        toggleWorks();
      }
      return;
    }
    if (state.index < 0) {
      start(entry, works: works);
      return;
    }
    emit(
      TrailState(
        stops: <TrailStop>[
          ...state.stops.take(state.index + 1),
          TrailStop(entry, works: works),
        ],
        index: state.index + 1,
      ),
    );
  }

  /// Flips the current stop between The Surface and The Works (not a new
  /// step).
  void toggleWorks() {
    final TrailStop? stop = state.current;
    if (stop == null) {
      return;
    }
    emit(
      TrailState(
        stops: <TrailStop>[
          for (var i = 0; i < state.stops.length; i++)
            i == state.index
                ? TrailStop(stop.entry, works: !stop.works)
                : state.stops[i],
        ],
        index: state.index,
      ),
    );
  }

  void back() {
    if (state.canGoBack) {
      emit(TrailState(stops: state.stops, index: state.index - 1));
    }
  }

  void forward() {
    if (state.canGoForward) {
      emit(TrailState(stops: state.stops, index: state.index + 1));
    }
  }

  /// Jumps back to the first word; the words after it stay reachable with
  /// forward.
  void root() {
    if (state.index > 0) {
      emit(TrailState(stops: state.stops, index: 0));
    }
  }

  /// Home: the trail ends.
  void clear() => emit(const TrailState());
}
