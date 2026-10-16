import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// `pendingFeature`: a word was submitted, but lookup arrives in M2.
enum SearchStatus { idle, pendingFeature }

@immutable
class SearchState {
  const SearchState({this.query = '', this.status = SearchStatus.idle});

  /// The text currently in the search bubble (kept in sync via `changed`).
  final String query;
  final SearchStatus status;

  @override
  bool operator ==(Object other) =>
      other is SearchState && other.query == query && other.status == status;

  @override
  int get hashCode => Object.hash(query, status);
}

class SearchCubit extends Cubit<SearchState> {
  SearchCubit() : super(const SearchState());

  /// Called on every keystroke. Editing clears any pending notice.
  void changed(String text) => emit(SearchState(query: text));

  /// Called when the keyboard's Search key is pressed.
  void submit() {
    final bool isBlank = state.query.trim().isEmpty;
    emit(
      SearchState(
        query: state.query,
        status: isBlank ? SearchStatus.idle : SearchStatus.pendingFeature,
      ),
    );
  }

  /// Home: back to an empty, idle search. Because the query is real state,
  /// this differs from any typed state, submitted or not.
  void reset() => emit(const SearchState());
}
