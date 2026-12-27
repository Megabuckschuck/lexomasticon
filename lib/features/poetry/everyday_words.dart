import 'package:flutter/services.dart';

/// Built by `tool/everyday_words.dart` from the English Speller Database.
const String everydayWordsAsset = 'assets/words/everyday.txt';

/// The everyday seed words, loaded once at start-up (`bootstrap`).
class EverydayWords {
  const EverydayWords(this.words);

  /// Sorted, lower case.
  final List<String> words;

  /// [word] or the word it is a form of: `effects`, `stories`, `baited`,
  /// `breaking`. The list itself holds few plurals and verb forms.
  bool containsForm(String word) {
    final Set<String> stems = <String>{word};
    for (final (String ending, List<String> instead)
        in const <(String, List<String>)>[
          ('s', <String>['']),
          ('es', <String>['']),
          ('ies', <String>['y']),
          ('ied', <String>['y']),
          ('ed', <String>['', 'e']),
          ('ing', <String>['', 'e']),
          ('er', <String>['', 'e']),
          ('est', <String>['', 'e']),
          ('ly', <String>['']),
        ]) {
      if (!word.endsWith(ending)) {
        continue;
      }
      final String stem = word.substring(0, word.length - ending.length);
      for (final String s in instead) {
        stems.add('$stem$s');
      }
      // stopped → stop
      if (stem.length > 2 && stem[stem.length - 1] == stem[stem.length - 2]) {
        stems.add(stem.substring(0, stem.length - 1));
      }
    }
    return words.any(stems.contains);
  }
}

/// The bundled everyday words; none (library words only) if the asset
/// can't be read.
Future<EverydayWords> loadEverydayWords(AssetBundle bundle) async {
  try {
    // Read once; the bundle needn't keep its own 290 KB copy.
    final String text = await bundle.loadString(
      everydayWordsAsset,
      cache: false,
    );
    return EverydayWords(<String>[
      for (final String w in text.split('\n'))
        if (w.isNotEmpty) w,
    ]);
  } on Object {
    return const EverydayWords(<String>[]);
  }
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
