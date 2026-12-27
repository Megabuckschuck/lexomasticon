import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/features/corpus/domain/corpus_index.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/corpus/domain/word_search.dart';
import 'package:lexomasticon/features/funnel/domain/british_spelling.dart';
import 'package:lexomasticon/features/search/launch_page.dart';

/// `searching`: waiting for the library to finish loading. `launch`: the
/// query named a page (e.g. "Poetry Corner"), not a word.
enum SearchStatus { idle, searching, found, notFound, launch }

/// Search-as-you-type settings (M8): letters before it starts, words listed
/// in all, how many of those come before the closest, and meaning matches.
typedef PredictLimits = ({int from, int count, int before, int meanings});

@immutable
class SearchState {
  const SearchState({
    this.query = '',
    this.status = SearchStatus.idle,
    this.entry,
    this.suggestions = const <Entry>[],
    this.launch,
    this.closestWords = const <Entry>[],
    this.closest = 0,
    this.meaningMatches = const <Entry>[],
  });

  /// The text currently in the search bubble (kept in sync via `changed`).
  final String query;
  final SearchStatus status;

  /// The entry that was found (status `found`).
  final Entry? entry;

  /// Words offered after a miss (status `notFound`): near misses, else the
  /// words starting with the query when the drop-down isn't open.
  final List<Entry> suggestions;

  /// The page to open (status `launch`).
  final LaunchPage? launch;

  /// The drop-down (M8): titles around the typed word, A to Z.
  final List<Entry> closestWords;

  /// Index in [closestWords] of the closest one.
  final int closest;

  /// Entries whose definitions, family or synonyms mention the typed text.
  final List<Entry> meaningMatches;

  bool get isPredicting => closestWords.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      other is SearchState &&
      other.query == query &&
      other.status == status &&
      other.entry == entry &&
      other.launch == launch &&
      listEquals(other.suggestions, suggestions) &&
      listEquals(other.closestWords, closestWords) &&
      other.closest == closest &&
      listEquals(other.meaningMatches, meaningMatches);

  @override
  int get hashCode => Object.hash(
    query,
    status,
    entry,
    launch,
    Object.hashAll(suggestions),
    Object.hashAll(closestWords),
    closest,
    Object.hashAll(meaningMatches),
  );
}

/// Looks words up in the library. It never navigates: the home page listens
/// for `found` and opens the entry.
class SearchCubit extends Cubit<SearchState> {
  SearchCubit({
    required Future<CorpusIndex?> Function() corpus,
    int Function()? suggestionLimit,
    PredictLimits Function()? predict,
    bool Function(String word)? isEverydayWord,
    void Function(String word)? onSearch,
  }) : _corpus = corpus,
       _suggestionLimit = suggestionLimit,
       _predict = predict,
       _isEverydayWord = isEverydayWord,
       _onSearch = onSearch,
       super(const SearchState());

  /// Completes with the index, or null if the library failed to load.
  final Future<CorpusIndex?> Function() _corpus;
  final int Function()? _suggestionLimit;

  /// Null: no drop-down.
  final PredictLimits Function()? _predict;

  /// A real English word (American spellings included) is never swapped for
  /// a near miss.
  final bool Function(String word)? _isEverydayWord;

  /// Told the display title of every entry found (feeds Recent Words).
  /// Misses are not reported.
  final void Function(String word)? _onSearch;

  /// Called on every keystroke. Editing clears any notice, then fills the
  /// drop-down once enough letters are in.
  Future<void> changed(String text) async {
    final SearchState typed = SearchState(query: text);
    emit(typed);
    final PredictLimits? limits = _predict?.call();
    if (limits == null || WordSearch.typedLength(text) < limits.from) {
      return;
    }
    final CorpusIndex? index = await _corpus();
    // Later typing, Search or Home while waiting wins.
    if (isClosed || !identical(state, typed) || index == null) {
      return;
    }
    emit(_predicting(text, SearchStatus.idle, index, limits));
  }

  /// The library or the drop-down settings changed: redo an open list.
  Future<void> refresh() async {
    if (state.isPredicting) {
      await changed(state.query);
    }
  }

  static SearchState _predicting(
    String query,
    SearchStatus status,
    CorpusIndex index,
    PredictLimits limits, {
    List<Entry> suggestions = const <Entry>[],
  }) {
    final ClosestWords near = index.words.closest(
      query,
      before: limits.before,
      count: limits.count,
    );
    return SearchState(
      query: query,
      status: status,
      suggestions: suggestions,
      closestWords: near.words,
      closest: near.closest,
      meaningMatches: index.words.mentioning(
        query,
        limit: limits.meanings,
        except: near.words,
      ),
    );
  }

  /// A word tapped in the drop-down.
  void open(Entry entry) {
    emit(
      SearchState(
        query: entry.displayTitle,
        status: SearchStatus.found,
        entry: entry,
      ),
    );
    _onSearch?.call(entry.displayTitle);
  }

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
    final Entry? entry =
        index.find(query) ??
        index.find(kAmericanToBritish[wordsOnly(query)] ?? '');
    if (entry == null) {
      _missed(query, index);
      return;
    }
    emit(SearchState(query: query, status: SearchStatus.found, entry: entry));
    _onSearch?.call(entry.displayTitle);
  }

  /// No such title. A slip of a letter or two that fits one word opens it;
  /// several are offered instead of guessing.
  void _missed(String query, CorpusIndex index) {
    final Entry? same = index.words.sameLetters(query);
    if (same != null) {
      open(same);
      return;
    }
    final List<Entry> near = index.words.nearMisses(query);
    final String typed = wordsOnly(query);
    final bool real =
        kAmericanToBritish.containsKey(typed) ||
        (_isEverydayWord?.call(typed) ?? false) ||
        (_isEverydayWord?.call(query.trim().toLowerCase()) ?? false);
    if (near.length == 1 &&
        !real &&
        WordSearch.isSureSlip(query, near.single)) {
      open(near.single);
      return;
    }
    final int offered = _suggestionLimit?.call() ?? 0;
    final PredictLimits? limits = _predict?.call();
    if (limits != null && WordSearch.typedLength(query) >= limits.from) {
      emit(
        _predicting(
          query,
          SearchStatus.notFound,
          index,
          limits,
          suggestions: near.take(offered).toList(),
        ),
      );
      return;
    }
    emit(
      SearchState(
        query: query,
        status: SearchStatus.notFound,
        suggestions: near.isEmpty
            ? index.suggest(query, offered)
            : near.take(offered).toList(),
      ),
    );
  }

  /// Runs [word] as if it had been typed and submitted (Recent Words and
  /// suggestion taps).
  Future<void> search(String word) {
    emit(SearchState(query: word));
    return submit();
  }

  /// Home: back to an empty, idle search. Because the query is real state,
  /// this differs from any typed state, submitted or not.
  void reset() => emit(const SearchState());
}
