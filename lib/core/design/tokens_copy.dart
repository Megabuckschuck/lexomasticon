import 'package:flutter/widgets.dart';

import 'package:lexomasticon/core/design/json_readers.dart';

/// One canopy link: a stable [id] (used for test keys and, later, routing)
/// and the visible [label].
@immutable
class CanopyLinkSpec {
  const CanopyLinkSpec({required this.id, required this.label});

  final String id;
  final String label;
}

/// Every user-visible string. `{count}` inside the counter formats is a
/// format token replaced by the number, not a visual literal.
@immutable
class CopyStrings {
  const CopyStrings({
    required this.appTitle,
    required this.title,
    required this.titleSemanticsLabel,
    required this.tagline,
    required this.canopyLinks,
    required this.flavourText,
    required this.searchHint,
    required this.searchSemanticsLabel,
    required this.searchNotFound,
    required this.searchLibraryUnavailable,
    required this.entryPartOfSpeechFormat,
    required this.entryDefinitionLabel,
    required this.entryHeadwordSeparator,
    required this.entryDefinitionMissing,
    required this.entryRelatedLabel,
    required this.entryRelatedSeparator,
    required this.entryWorksButton,
    required this.entryWorksPending,
    required this.homeLabel,
    required this.homeSemanticsLabel,
    required this.exitSemanticsLabel,
    required this.recentWordsLabel,
    required this.recentWordsEmpty,
    required this.entryCounterFormatOne,
    required this.entryCounterFormatMany,
    required this.entryCounterPlaceholder,
    required this.entryCounterSemanticsFormat,
    required this.entryCounterSemanticsFormatOne,
    required this.entryCounterSemanticsPlaceholder,
    required this.navBackSemanticsLabel,
    required this.navForwardSemanticsLabel,
    required this.rootLabel,
    required this.rootSemanticsLabel,
    required this.entryListBullet,
    required this.entryLinkMissingFormat,
    required this.entryWorksReturn,
    required this.levelSimple,
    required this.levelStandard,
    required this.levelAdvanced,
    required this.levelLexomasticon,
    required this.entryLevelMissing,
    required this.lineageLabel,
    required this.lineageExtendedFormat,
    required this.lineageOpenFormat,
    required this.lineageEmpty,
  });

  factory CopyStrings.fromJson(
    Map<String, Object?> json, {
    required CopyStrings fallback,
  }) {
    return CopyStrings(
      appTitle: readString(json, 'appTitle', fallback.appTitle),
      title: readString(json, 'title', fallback.title),
      titleSemanticsLabel: readString(
        json,
        'titleSemanticsLabel',
        fallback.titleSemanticsLabel,
      ),
      tagline: readString(json, 'tagline', fallback.tagline),
      canopyLinks: readCanopyLinks(json, 'canopyLinks', fallback.canopyLinks),
      flavourText: readString(json, 'flavourText', fallback.flavourText),
      searchHint: readString(json, 'searchHint', fallback.searchHint),
      searchSemanticsLabel: readString(
        json,
        'searchSemanticsLabel',
        fallback.searchSemanticsLabel,
      ),
      searchNotFound: readString(
        json,
        'searchNotFound',
        fallback.searchNotFound,
      ),
      homeLabel: readString(json, 'homeLabel', fallback.homeLabel),
      homeSemanticsLabel: readString(
        json,
        'homeSemanticsLabel',
        fallback.homeSemanticsLabel,
      ),
      exitSemanticsLabel: readString(
        json,
        'exitSemanticsLabel',
        fallback.exitSemanticsLabel,
      ),
      recentWordsLabel: readString(
        json,
        'recentWordsLabel',
        fallback.recentWordsLabel,
      ),
      recentWordsEmpty: readString(
        json,
        'recentWordsEmpty',
        fallback.recentWordsEmpty,
      ),
      entryCounterFormatOne: readString(
        json,
        'entryCounterFormatOne',
        fallback.entryCounterFormatOne,
      ),
      entryCounterFormatMany: readString(
        json,
        'entryCounterFormatMany',
        fallback.entryCounterFormatMany,
      ),
      entryCounterPlaceholder: readString(
        json,
        'entryCounterPlaceholder',
        fallback.entryCounterPlaceholder,
      ),
      entryCounterSemanticsFormat: readString(
        json,
        'entryCounterSemanticsFormat',
        fallback.entryCounterSemanticsFormat,
      ),
      entryCounterSemanticsFormatOne: readString(
        json,
        'entryCounterSemanticsFormatOne',
        fallback.entryCounterSemanticsFormatOne,
      ),
      entryCounterSemanticsPlaceholder: readString(
        json,
        'entryCounterSemanticsPlaceholder',
        fallback.entryCounterSemanticsPlaceholder,
      ),
      searchLibraryUnavailable: readString(
        json,
        'searchLibraryUnavailable',
        fallback.searchLibraryUnavailable,
      ),
      entryPartOfSpeechFormat: readString(
        json,
        'entryPartOfSpeechFormat',
        fallback.entryPartOfSpeechFormat,
      ),
      entryDefinitionLabel: readString(
        json,
        'entryDefinitionLabel',
        fallback.entryDefinitionLabel,
      ),
      entryHeadwordSeparator: readString(
        json,
        'entryHeadwordSeparator',
        fallback.entryHeadwordSeparator,
      ),
      entryDefinitionMissing: readString(
        json,
        'entryDefinitionMissing',
        fallback.entryDefinitionMissing,
      ),
      entryRelatedLabel: readString(
        json,
        'entryRelatedLabel',
        fallback.entryRelatedLabel,
      ),
      entryRelatedSeparator: readString(
        json,
        'entryRelatedSeparator',
        fallback.entryRelatedSeparator,
      ),
      entryWorksButton: readString(
        json,
        'entryWorksButton',
        fallback.entryWorksButton,
      ),
      entryWorksPending: readString(
        json,
        'entryWorksPending',
        fallback.entryWorksPending,
      ),
      navBackSemanticsLabel: readString(
        json,
        'navBackSemanticsLabel',
        fallback.navBackSemanticsLabel,
      ),
      navForwardSemanticsLabel: readString(
        json,
        'navForwardSemanticsLabel',
        fallback.navForwardSemanticsLabel,
      ),
      rootLabel: readString(json, 'rootLabel', fallback.rootLabel),
      rootSemanticsLabel: readString(
        json,
        'rootSemanticsLabel',
        fallback.rootSemanticsLabel,
      ),
      entryListBullet: readString(
        json,
        'entryListBullet',
        fallback.entryListBullet,
      ),
      entryLinkMissingFormat: readString(
        json,
        'entryLinkMissingFormat',
        fallback.entryLinkMissingFormat,
      ),
      entryWorksReturn: readString(
        json,
        'entryWorksReturn',
        fallback.entryWorksReturn,
      ),
      levelSimple: readString(json, 'levelSimple', fallback.levelSimple),
      levelStandard: readString(json, 'levelStandard', fallback.levelStandard),
      levelAdvanced: readString(json, 'levelAdvanced', fallback.levelAdvanced),
      levelLexomasticon: readString(
        json,
        'levelLexomasticon',
        fallback.levelLexomasticon,
      ),
      entryLevelMissing: readString(
        json,
        'entryLevelMissing',
        fallback.entryLevelMissing,
      ),
      lineageLabel: readString(json, 'lineageLabel', fallback.lineageLabel),
      lineageExtendedFormat: readString(
        json,
        'lineageExtendedFormat',
        fallback.lineageExtendedFormat,
      ),
      lineageOpenFormat: readString(
        json,
        'lineageOpenFormat',
        fallback.lineageOpenFormat,
      ),
      lineageEmpty: readString(json, 'lineageEmpty', fallback.lineageEmpty),
    );
  }

  final String appTitle;
  final String title;
  final String titleSemanticsLabel;
  final String tagline;
  final List<CanopyLinkSpec> canopyLinks;
  final String flavourText;
  final String searchHint;
  final String searchSemanticsLabel;

  /// A missed search; `{query}` is replaced by the typed word.
  final String searchNotFound;
  final String searchLibraryUnavailable;

  /// The entry's part-of-speech line: `{word}` and `{pos}` are replaced.
  final String entryPartOfSpeechFormat;
  final String entryDefinitionLabel;

  /// Between the crimson headword and the definition text.
  final String entryHeadwordSeparator;
  final String entryDefinitionMissing;
  final String entryRelatedLabel;
  final String entryRelatedSeparator;
  final String entryWorksButton;

  /// Shown after the With The Works button is tapped (until Milestone 3).
  final String entryWorksPending;

  /// The definition label plus the space before the definition.
  String get definitionLead => _lead(entryDefinitionLabel);

  /// The Related Entries label plus the space before the words.
  String get relatedLead => _lead(entryRelatedLabel);

  static String _lead(String label) => label.isEmpty ? '' : '$label ';

  String notFoundLine(String query) =>
      searchNotFound.replaceAll('{query}', query);

  String partOfSpeechLine(String word, String pos) => entryPartOfSpeechFormat
      .replaceAll('{word}', word)
      .replaceAll('{pos}', pos);

  String linkMissingLine(String word) =>
      entryLinkMissingFormat.replaceAll('{word}', word);

  String lineageExtendedLine(String word) =>
      lineageExtendedFormat.replaceAll('{word}', word);

  String lineageOpenLine(String word) =>
      lineageOpenFormat.replaceAll('{word}', word);

  /// Return to Root's VoiceOver label; `{word}` is the first word.
  String rootSemanticsLine(String word) =>
      rootSemanticsLabel.replaceAll('{word}', word);
  final String homeLabel;
  final String homeSemanticsLabel;

  /// VoiceOver label of the X exit button.
  final String exitSemanticsLabel;

  /// The history button's tooltip and VoiceOver label.
  final String recentWordsLabel;

  /// Shown in the history dropdown when there are no recent words.
  final String recentWordsEmpty;
  final String entryCounterFormatOne;
  final String entryCounterFormatMany;
  final String entryCounterPlaceholder;
  final String entryCounterSemanticsFormat;
  final String entryCounterSemanticsFormatOne;
  final String entryCounterSemanticsPlaceholder;

  final String navBackSemanticsLabel;

  final String navForwardSemanticsLabel;

  final String rootLabel;

  final String rootSemanticsLabel;

  /// Shown before each list item.
  final String entryListBullet;

  /// VoiceOver for a link to a word with no file yet; {word} is replaced.
  final String entryLinkMissingFormat;

  /// The With The Works button once The Works is open.
  final String entryWorksReturn;

  final String levelSimple;

  final String levelStandard;

  final String levelAdvanced;

  final String levelLexomasticon;

  /// Editorial Flag text when a level has no definition yet.
  final String entryLevelMissing;

  /// Heading over the lineage web.
  final String lineageLabel;

  /// Heading over a word's own relatives; {word} is replaced.
  final String lineageExtendedFormat;

  /// The action that opens an expanded relative; {word} is replaced.
  final String lineageOpenFormat;

  /// Shown in an expanded relative that has no relatives of its own.
  final String lineageEmpty;

  CopyStrings copyWith({
    String? appTitle,
    String? title,
    String? titleSemanticsLabel,
    String? tagline,
    List<CanopyLinkSpec>? canopyLinks,
    String? flavourText,
    String? searchHint,
    String? searchSemanticsLabel,
    String? searchNotFound,
    String? searchLibraryUnavailable,
    String? entryPartOfSpeechFormat,
    String? entryDefinitionLabel,
    String? entryHeadwordSeparator,
    String? entryDefinitionMissing,
    String? entryRelatedLabel,
    String? entryRelatedSeparator,
    String? entryWorksButton,
    String? entryWorksPending,
    String? homeLabel,
    String? homeSemanticsLabel,
    String? exitSemanticsLabel,
    String? recentWordsLabel,
    String? recentWordsEmpty,
    String? entryCounterFormatOne,
    String? entryCounterFormatMany,
    String? entryCounterPlaceholder,
    String? entryCounterSemanticsFormat,
    String? entryCounterSemanticsFormatOne,
    String? entryCounterSemanticsPlaceholder,
    String? navBackSemanticsLabel,
    String? navForwardSemanticsLabel,
    String? rootLabel,
    String? rootSemanticsLabel,
    String? entryListBullet,
    String? entryLinkMissingFormat,
    String? entryWorksReturn,
    String? levelSimple,
    String? levelStandard,
    String? levelAdvanced,
    String? levelLexomasticon,
    String? entryLevelMissing,
    String? lineageLabel,
    String? lineageExtendedFormat,
    String? lineageOpenFormat,
    String? lineageEmpty,
  }) {
    return CopyStrings(
      appTitle: appTitle ?? this.appTitle,
      title: title ?? this.title,
      titleSemanticsLabel: titleSemanticsLabel ?? this.titleSemanticsLabel,
      tagline: tagline ?? this.tagline,
      canopyLinks: canopyLinks ?? this.canopyLinks,
      flavourText: flavourText ?? this.flavourText,
      searchHint: searchHint ?? this.searchHint,
      searchSemanticsLabel: searchSemanticsLabel ?? this.searchSemanticsLabel,
      searchNotFound: searchNotFound ?? this.searchNotFound,
      homeLabel: homeLabel ?? this.homeLabel,
      homeSemanticsLabel: homeSemanticsLabel ?? this.homeSemanticsLabel,
      exitSemanticsLabel: exitSemanticsLabel ?? this.exitSemanticsLabel,
      recentWordsLabel: recentWordsLabel ?? this.recentWordsLabel,
      recentWordsEmpty: recentWordsEmpty ?? this.recentWordsEmpty,
      entryCounterFormatOne:
          entryCounterFormatOne ?? this.entryCounterFormatOne,
      entryCounterFormatMany:
          entryCounterFormatMany ?? this.entryCounterFormatMany,
      entryCounterPlaceholder:
          entryCounterPlaceholder ?? this.entryCounterPlaceholder,
      entryCounterSemanticsFormat:
          entryCounterSemanticsFormat ?? this.entryCounterSemanticsFormat,
      entryCounterSemanticsFormatOne:
          entryCounterSemanticsFormatOne ?? this.entryCounterSemanticsFormatOne,
      entryCounterSemanticsPlaceholder:
          entryCounterSemanticsPlaceholder ??
          this.entryCounterSemanticsPlaceholder,
      searchLibraryUnavailable:
          searchLibraryUnavailable ?? this.searchLibraryUnavailable,
      entryPartOfSpeechFormat:
          entryPartOfSpeechFormat ?? this.entryPartOfSpeechFormat,
      entryDefinitionLabel: entryDefinitionLabel ?? this.entryDefinitionLabel,
      entryHeadwordSeparator:
          entryHeadwordSeparator ?? this.entryHeadwordSeparator,
      entryDefinitionMissing:
          entryDefinitionMissing ?? this.entryDefinitionMissing,
      entryRelatedLabel: entryRelatedLabel ?? this.entryRelatedLabel,
      entryRelatedSeparator:
          entryRelatedSeparator ?? this.entryRelatedSeparator,
      entryWorksButton: entryWorksButton ?? this.entryWorksButton,
      entryWorksPending: entryWorksPending ?? this.entryWorksPending,
      navBackSemanticsLabel:
          navBackSemanticsLabel ?? this.navBackSemanticsLabel,
      navForwardSemanticsLabel:
          navForwardSemanticsLabel ?? this.navForwardSemanticsLabel,
      rootLabel: rootLabel ?? this.rootLabel,
      rootSemanticsLabel: rootSemanticsLabel ?? this.rootSemanticsLabel,
      entryListBullet: entryListBullet ?? this.entryListBullet,
      entryLinkMissingFormat:
          entryLinkMissingFormat ?? this.entryLinkMissingFormat,
      entryWorksReturn: entryWorksReturn ?? this.entryWorksReturn,
      levelSimple: levelSimple ?? this.levelSimple,
      levelStandard: levelStandard ?? this.levelStandard,
      levelAdvanced: levelAdvanced ?? this.levelAdvanced,
      levelLexomasticon: levelLexomasticon ?? this.levelLexomasticon,
      entryLevelMissing: entryLevelMissing ?? this.entryLevelMissing,
      lineageLabel: lineageLabel ?? this.lineageLabel,
      lineageExtendedFormat:
          lineageExtendedFormat ?? this.lineageExtendedFormat,
      lineageOpenFormat: lineageOpenFormat ?? this.lineageOpenFormat,
      lineageEmpty: lineageEmpty ?? this.lineageEmpty,
    );
  }
}

/// ON/OFF switches. There is deliberately no switch for Home: it is always
/// shown.
@immutable
class FeatureToggles {
  const FeatureToggles({
    required this.showFlavourText,
    required this.showCanopyLinks,
    required this.showSearchIcon,
    required this.showHomeLabel,
    required this.showEntryCounter,
  });

  factory FeatureToggles.fromJson(
    Map<String, Object?> json, {
    required FeatureToggles fallback,
  }) {
    return FeatureToggles(
      showFlavourText: readBool(
        json,
        'showFlavourText',
        fallback.showFlavourText,
      ),
      showCanopyLinks: readBool(
        json,
        'showCanopyLinks',
        fallback.showCanopyLinks,
      ),
      showSearchIcon: readBool(json, 'showSearchIcon', fallback.showSearchIcon),
      showHomeLabel: readBool(json, 'showHomeLabel', fallback.showHomeLabel),
      showEntryCounter: readBool(
        json,
        'showEntryCounter',
        fallback.showEntryCounter,
      ),
    );
  }

  final bool showFlavourText;
  final bool showCanopyLinks;
  final bool showSearchIcon;
  final bool showHomeLabel;
  final bool showEntryCounter;

  FeatureToggles copyWith({
    bool? showFlavourText,
    bool? showCanopyLinks,
    bool? showSearchIcon,
    bool? showHomeLabel,
    bool? showEntryCounter,
  }) {
    return FeatureToggles(
      showFlavourText: showFlavourText ?? this.showFlavourText,
      showCanopyLinks: showCanopyLinks ?? this.showCanopyLinks,
      showSearchIcon: showSearchIcon ?? this.showSearchIcon,
      showHomeLabel: showHomeLabel ?? this.showHomeLabel,
      showEntryCounter: showEntryCounter ?? this.showEntryCounter,
    );
  }
}
