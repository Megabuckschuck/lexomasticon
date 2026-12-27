import 'package:flutter/services.dart';

/// Built by `tool/everyday_words.dart` from the English Speller Database.
const String everydayWordsAsset = 'assets/words/everyday.txt';

/// Forms no ending rule finds.
final Set<String> _irregular =
    ('arose ate awoke beat became been began begun bent best bet better bit '
            'bitten bled blew blown bore born borne bought bound bred broke broken '
            'brought built burnt burst calves came cast caught children chose '
            'chosen clung crept cut dealt did done dove drank drawn dreamt drew '
            'driven drove drunk dug dwelt eaten fallen fed feet fell felt fled flew '
            'flown flung forgave forgot forgotten fought found froze frozen gave '
            'geese given gone gotten grew ground grown halves heard held hidden '
            'hooves hung kept knelt knew knives known laid lain leant leapt learnt '
            'least leaves left lent less lice lit lives loaves lost made meant men '
            'met mice mown oxen paid people proven ran rang ridden risen rode rose '
            'rung said sang sank sat saw sawn seen selves sent sewn shaken shed '
            'shelves shone shook shorn shot shown shrank shrunk slain slept slew '
            'slid slung smelt sold sought sown spat sped spelt spent spilt split '
            'spoilt spoke spoken sprang spread sprung spun stank stole stolen stood '
            'strewn stricken strode struck strung stuck stung stunk sung sunk swam '
            'swept swollen swore sworn swum swung taken taught teeth thieves '
            'thought threw thrown told took tore torn trod trodden understood was '
            'went wept were wives woke woken wolves women won wore worn worse worst '
            'wound wove woven written wrote wrung')
        .split(' ')
        .toSet();

/// The everyday seed words, loaded once at start-up (`bootstrap`).
class EverydayWords {
  const EverydayWords(this.words);

  /// Sorted, lower case.
  final List<String> words;

  /// [word] or the word it is a form of: `effects`, `stories`, `baited`,
  /// `breaking`, `tore`. The list itself holds few plurals and verb forms.
  /// With no list loaded every word counts, so none is ever corrected.
  bool containsForm(String word) {
    if (words.isEmpty || _irregular.contains(word)) {
      return true;
    }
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
