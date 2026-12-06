import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/features/corpus/domain/corpus_index.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/search/launch_page.dart';

/// `searching`: waiting for the library to finish loading. `launch`: the
/// query named a page (e.g. "Poetry Corner"), not a word.
enum SearchStatus { idle, searching, found, notFound, launch }

@immutable
class SearchState {
  const SearchState({
    this.query = '',
    this.status = SearchStatus.idle,
    this.entry,
    this.suggestions = const <Entry>[],
    this.launch,
  });

  /// The text currently in the search bubble (kept in sync via `changed`).
  final String query;
  final SearchStatus status;

  /// The entry that was found (status `found`).
  final Entry? entry;

  /// Prefix matches for a missed search (status `notFound`).
  final List<Entry> suggestions;

  /// The page to open (status `launch`).
  final LaunchPage? launch;

  @override
  bool operator ==(Object other) =>
      other is SearchState &&
      other.query == query &&
      other.status == status &&
      other.entry == entry &&
      other.launch == launch &&
      listEquals(other.suggestions, suggestions);

  @override
  int get hashCode =>
      Object.hash(query, status, entry, launch, Object.hashAll(suggestions));
}

/// Looks words up in the library. It never navigates: the home page listens
/// for `found` and opens the entry.
class SearchCubit extends Cubit<SearchState> {
  SearchCubit({
    required Future<CorpusIndex?> Function() corpus,
    int Function()? suggestionLimit,
    void Function(String word)? onSearch,
  }) : _corpus = corpus,
       _suggestionLimit = suggestionLimit,
       _onSearch = onSearch,
       super(const SearchState());

  /// Completes with the index, or null if the library failed to load.
  final Future<CorpusIndex?> Function() _corpus;
  final int Function()? _suggestionLimit;

  /// Told the display title of every entry found (feeds Recent Words).
  /// Misses are not reported.
  final void Function(String word)? _onSearch;

  /// Called on every keystroke. Editing clears any notice.
  void changed(String text) => emit(SearchState(query: text));

  /// Called when the keyboard's Search key is pressed.
  /// The query gets [fixCase] first, so the field and the "No entry" line
  /// show "Lexomasticon" however it was typed.
  Future<void> submit() async {
    final String query = fixCase(state.query);
    if (query.trim().isEmpty) {
      emit(SearchState(query: query));
      return;
    }
    // A page name opens that page; never "not found", never Recent History.
    final LaunchPage? page = launchPageFor(query);
    if (page != null) {
      emit(SearchState(status: SearchStatus.launch, launch: page));
      return;
    }
    final SearchState searching = SearchState(
      query: query,
      status: SearchStatus.searching,
    );
    emit(searching);
    final CorpusIndex? index = await _corpus();
    // Typing, Home or a newer search while waiting wins.
    if (isClosed || !identical(state, searching)) {
      return;
    }
    if (index == null) {
      emit(SearchState(query: query));
      return;
    }
    final Entry? entry = index.find(query);
    if (entry == null) {
      emit(
        SearchState(
          query: query,
          status: SearchStatus.notFound,
          suggestions: index.suggest(query, _suggestionLimit?.call() ?? 0),
        ),
      );
      return;
    }
    emit(SearchState(query: query, status: SearchStatus.found, entry: entry));
    _onSearch?.call(entry.displayTitle);
  }

  /// Runs [word] as if it had been typed and submitted (Recent Words and
  /// suggestion taps).
  Future<void> search(String word) {
    changed(word);
    return submit();
  }

  /// Home: back to an empty, idle search. Because the query is real state,
  /// this differs from any typed state, submitted or not.
  void reset() => emit(const SearchState());
}
