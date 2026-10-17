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
  SearchCubit({void Function(String word)? onSearch})
    : _onSearch = onSearch,
      super(const SearchState());

  /// Told about every non-blank search (feeds Recent Words).
  final void Function(String word)? _onSearch;

  /// Called on every keystroke. Editing clears any pending notice.
  void changed(String text) => emit(SearchState(query: text));

  /// Called when the keyboard's Search key is pressed.
  void submit() {
    final bool isBlank = state.query.trim().isEmpty;
    if (!isBlank) {
      _onSearch?.call(state.query);
    }
    emit(
      SearchState(
        query: state.query,
        status: isBlank ? SearchStatus.idle : SearchStatus.pendingFeature,
      ),
    );
  }

  /// Runs [word] as if it had been typed and submitted (Recent Words taps).
  void search(String word) {
    changed(word);
    submit();
  }

  /// Home: back to an empty, idle search. Because the query is real state,
  /// this differs from any typed state, submitted or not.
  void reset() => emit(const SearchState());
}
