/// The five base styles from his poetry-partner file. A custom style is
/// flavour on top of one of these; the base style's shape always applies.
enum PoemStyle {
  regular(<int>[4, 4]),
  threeStanzas(<int>[4, 4, 4]),
  haiku(<int>[3]),
  limerick(<int>[5]),
  sonnet(<int>[14]);

  const PoemStyle(this.stanzas);

  /// Lines per stanza, in order.
  final List<int> stanzas;

  int get lineCount => stanzas.fold(0, (int sum, int n) => sum + n);

  /// Haiku and Limerick are fixed short forms: no custom style (his §3).
  bool get allowsCustomStyle => this != haiku && this != limerick;
}

enum PoemTone { playful, contrast, sad, calm }

/// What the reader filled in. Only [theme] is required; [style] always has a
/// value.
class PoemRequest {
  const PoemRequest({
    required this.theme,
    this.style = PoemStyle.regular,
    this.seed,
    this.scene = '',
    this.meaning = '',
    this.customStyle = '',
    this.tones = const <PoemTone>{},
  });

  /// Field limits (his file: theme 40, hard stop).
  static const int themeLimit = 40;
  static const int sceneLimit = 300;
  static const int meaningLimit = 300;

  final String theme;
  final PoemStyle style;

  /// The chosen library word, if any.
  final PoemSeed? seed;
  final String scene;
  final String meaning;
  final String customStyle;
  final Set<PoemTone> tones;

  bool get isReady => theme.trim().isNotEmpty;

  /// The custom style the prompt may use (dropped for Haiku and Limerick).
  String get effectiveCustomStyle =>
      style.allowsCustomStyle ? customStyle.trim() : '';
}

/// The seed word and the bits of its entry the poem leans on.
class PoemSeed {
  const PoemSeed({
    required this.word,
    this.definition = '',
    this.related = const <String>[],
  });

  final String word;
  final String definition;
  final List<String> related;

  /// Words shown in crimson: the seed and its related words (bounded).
  List<String> get keywords {
    final PoemSeed b = bounded();
    return <String>[b.word, ...b.related];
  }

  static const int wordBudget = 60;
  static const int relatedTermBudget = 40;
  static const int relatedCount = 12;
  static const int relatedTotalBudget = 400;
  static const int definitionBudget = 300;

  /// A copy safe to put in a prompt or a matcher: imported entries can hold
  /// any length of title or link, so everything is clipped (by code point),
  /// trimmed and de-duplicated.
  PoemSeed bounded() {
    final Set<String> seen = <String>{
      _clip(word.trim(), wordBudget).toLowerCase(),
    };
    final List<String> kept = <String>[];
    int total = 0;
    for (final String raw in related) {
      final String term = _clip(raw.trim(), relatedTermBudget);
      if (term.isEmpty || !seen.add(term.toLowerCase())) {
        continue;
      }
      if (kept.length == relatedCount ||
          total + term.length > relatedTotalBudget) {
        break;
      }
      kept.add(term);
      total += term.length;
    }
    return PoemSeed(
      word: _clip(word.trim(), wordBudget),
      definition: _clip(definition.trim(), definitionBudget),
      related: kept,
    );
  }
}

String _clip(String text, int max) {
  final List<int> runes = text.runes.toList();
  return runes.length <= max ? text : String.fromCharCodes(runes.take(max));
}
