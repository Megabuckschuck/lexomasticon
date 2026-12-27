/// Pages opened by typing their name in the search bubble instead of a word.
enum LaunchPage { poetryCorner, colourSearch }

const Map<String, LaunchPage> _phrases = <String, LaunchPage>{
  'poetry corner': LaunchPage.poetryCorner,
  // The name in his poetry-partner file.
  'poetry partner': LaunchPage.poetryCorner,
  'colour search': LaunchPage.colourSearch,
  'color search': LaunchPage.colourSearch,
  'colour swatches': LaunchPage.colourSearch,
  'colour swatch': LaunchPage.colourSearch,
};

/// The page [query] names, any case, extra spaces ignored; null for a word.
LaunchPage? launchPageFor(String query) =>
    _phrases[query.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ')];
