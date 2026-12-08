import 'package:flutter/services.dart';

/// Built by `tool/everyday_words.dart` from the English Speller Database.
const String everydayWordsAsset = 'assets/words/everyday.txt';

/// The bundled everyday words, sorted, one per line.
Future<List<String>> loadEverydayWords(AssetBundle bundle) async {
  // Read once per Poetry Corner visit; no need to keep 290 KB cached.
  final String text = await bundle.loadString(everydayWordsAsset, cache: false);
  return <String>[
    for (final String w in text.split('\n'))
      if (w.isNotEmpty) w,
  ];
}

/// Seed suggestions for [typed]: library titles first, then everyday words
/// that aren't already in the library.
List<String> seedSuggestions(
  String typed,
  Iterable<String> libraryTitles,
  List<String> everyday,
) {
  final String q = typed.trim().toLowerCase();
  if (q.isEmpty) {
    return const <String>[];
  }
  final List<String> library = <String>[
    for (final String t in libraryTitles)
      if (t.toLowerCase().startsWith(q)) t,
  ];
  final Set<String> seen = <String>{
    for (final String t in library) t.toLowerCase(),
  };
  return <String>[
    ...library,
    for (final String w in everyday)
      if (w.startsWith(q) && !seen.contains(w)) w,
  ];
}
