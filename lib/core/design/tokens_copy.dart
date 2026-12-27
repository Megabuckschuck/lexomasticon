import 'package:flutter/widgets.dart';

import 'package:lexomasticon/core/design/json_readers.dart';
import 'package:lexomasticon/core/design/tokens_colour.dart';
import 'package:lexomasticon/core/design/tokens_poetry.dart';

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
    required this.entryListBullet,
    required this.entryLabelSeparator,
    required this.entryLinkMissingFormat,
    required this.entryWorksReturn,
    required this.entryImagesButton,
    required this.entryImagesHide,
    required this.imagesNeedKey,
    required this.imagesFailed,
    required this.imagesNone,
    required this.imagesOpenSource,
    required this.imagesClose,
    required this.imagesOpenFailed,
    required this.levelStandard,
    required this.levelAdvanced,
    required this.levelLexomasticon,
    required this.levelElementary,
    required this.editorialFlagLabel,
    required this.sectionAwaitingEditorial,
    required this.linkUnavailableNotice,
    required this.trailArrow,
    required this.accordionSemanticsHint,
    this.poetry = const PoetryCopy(),
    this.extrasButton = 'Extras',
    this.extrasEmpty = 'No extras yet.',
    this.closestWords = 'Closest words',
    this.meaningMatches = 'In the meaning',
    this.colour = const ColourCopy(),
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
      entryListBullet: readString(
        json,
        'entryListBullet',
        fallback.entryListBullet,
      ),
      entryLabelSeparator: readString(
        json,
        'entryLabelSeparator',
        fallback.entryLabelSeparator,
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
      entryImagesButton: readString(
        json,
        'entryImagesButton',
        fallback.entryImagesButton,
      ),
      entryImagesHide: readString(
        json,
        'entryImagesHide',
        fallback.entryImagesHide,
      ),
      imagesNeedKey: readString(json, 'imagesNeedKey', fallback.imagesNeedKey),
      imagesFailed: readString(json, 'imagesFailed', fallback.imagesFailed),
      imagesOpenSource: readString(
        json,
        'imagesOpenSource',
        fallback.imagesOpenSource,
      ),
      imagesClose: readString(json, 'imagesClose', fallback.imagesClose),
      imagesOpenFailed: readString(
        json,
        'imagesOpenFailed',
        fallback.imagesOpenFailed,
      ),
      imagesNone: readString(json, 'imagesNone', fallback.imagesNone),
      levelStandard: readString(json, 'levelStandard', fallback.levelStandard),
      levelAdvanced: readString(json, 'levelAdvanced', fallback.levelAdvanced),
      levelLexomasticon: readString(
        json,
        'levelLexomasticon',
        fallback.levelLexomasticon,
      ),
      levelElementary: readString(
        json,
        'levelElementary',
        fallback.levelElementary,
      ),
      editorialFlagLabel: readString(
        json,
        'editorialFlagLabel',
        fallback.editorialFlagLabel,
      ),
      sectionAwaitingEditorial: readString(
        json,
        'sectionAwaitingEditorial',
        fallback.sectionAwaitingEditorial,
      ),
      linkUnavailableNotice: readString(
        json,
        'linkUnavailableNotice',
        fallback.linkUnavailableNotice,
      ),
      trailArrow: readString(json, 'trailArrow', fallback.trailArrow),
      accordionSemanticsHint: readString(
        json,
        'accordionSemanticsHint',
        fallback.accordionSemanticsHint,
      ),
      extrasButton: readString(json, 'extrasButton', fallback.extrasButton),
      extrasEmpty: readString(json, 'extrasEmpty', fallback.extrasEmpty),
      closestWords: readString(json, 'closestWords', fallback.closestWords),
      meaningMatches: readString(
        json,
        'meaningMatches',
        fallback.meaningMatches,
      ),
      colour: ColourCopy.fromJson(
        readGroup(json, 'colour'),
        fallback: fallback.colour,
      ),
      poetry: PoetryCopy.fromJson(
        readGroup(json, 'poetry'),
        fallback: fallback.poetry,
      ),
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

  String linkUnavailableLine(String word) =>
      linkUnavailableNotice.replaceAll('{word}', word);

  String linkMissingLine(String word) =>
      entryLinkMissingFormat.replaceAll('{word}', word);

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

  /// Shown before each list item.
  final String entryListBullet;

  /// Between a bold row label and its text (`Elementary Definition: …`).
  final String entryLabelSeparator;

  /// VoiceOver for a link to a word with no file yet; {word} is replaced.
  final String entryLinkMissingFormat;

  /// The With The Works button once The Works is open.
  final String entryWorksReturn;

  /// The See Images button on the Standard page.
  final String entryImagesButton;

  /// The See Images button once the pictures are showing.
  final String entryImagesHide;

  /// Shown instead of pictures when no image search key is set.
  final String imagesNeedKey;

  /// Shown when the pictures can't be fetched (offline, bad key).
  final String imagesFailed;

  /// Shown when the search finds no pictures.
  final String imagesNone;

  /// The button in a tapped picture that opens the page it came from.
  final String imagesOpenSource;

  /// Closes a tapped picture.
  final String imagesClose;

  /// Shown in a tapped picture when its page could not be opened.
  final String imagesOpenFailed;

  final String levelStandard;

  final String levelAdvanced;

  final String levelLexomasticon;

  /// Definitions Matrix labels for files that use level headings.
  final String levelElementary;

  /// The Drought Flag badge over a missing definition or section.
  final String editorialFlagLabel;

  /// Placeholder in an empty section or definition level.
  final String sectionAwaitingEditorial;

  /// Shown briefly when a link to a word with no file is tapped; {word} is replaced.
  final String linkUnavailableNotice;

  /// Between Continuum Trail words.
  final String trailArrow;

  /// VoiceOver hint on a folded section.
  final String accordionSemanticsHint;

  /// Poetry Corner (M7).
  final PoetryCopy poetry;

  /// The Home button (and page title) for his own offline pages.
  final String extrasButton;

  /// Shown on Extras when no page is bundled.
  final String extrasEmpty;

  /// Headings of the two search drop-down lists (M8).
  final String closestWords;
  final String meaningMatches;

  /// Colour Search (M8).
  final ColourCopy colour;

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
    String? entryListBullet,
    String? entryLabelSeparator,
    String? entryLinkMissingFormat,
    String? entryWorksReturn,
    String? entryImagesButton,
    String? entryImagesHide,
    String? imagesNeedKey,
    String? imagesFailed,
    String? imagesNone,
    String? imagesOpenSource,
    String? imagesClose,
    String? imagesOpenFailed,
    String? levelStandard,
    String? levelAdvanced,
    String? levelLexomasticon,
    String? levelElementary,
    String? editorialFlagLabel,
    String? sectionAwaitingEditorial,
    String? linkUnavailableNotice,
    String? trailArrow,
    String? accordionSemanticsHint,
    PoetryCopy? poetry,
    String? extrasButton,
    String? extrasEmpty,
    String? closestWords,
    String? meaningMatches,
    ColourCopy? colour,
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
      navBackSemanticsLabel:
          navBackSemanticsLabel ?? this.navBackSemanticsLabel,
      navForwardSemanticsLabel:
          navForwardSemanticsLabel ?? this.navForwardSemanticsLabel,
      entryListBullet: entryListBullet ?? this.entryListBullet,
      entryLabelSeparator: entryLabelSeparator ?? this.entryLabelSeparator,
      entryLinkMissingFormat:
          entryLinkMissingFormat ?? this.entryLinkMissingFormat,
      entryWorksReturn: entryWorksReturn ?? this.entryWorksReturn,
      entryImagesButton: entryImagesButton ?? this.entryImagesButton,
      entryImagesHide: entryImagesHide ?? this.entryImagesHide,
      imagesNeedKey: imagesNeedKey ?? this.imagesNeedKey,
      imagesFailed: imagesFailed ?? this.imagesFailed,
      imagesNone: imagesNone ?? this.imagesNone,
      imagesOpenSource: imagesOpenSource ?? this.imagesOpenSource,
      imagesClose: imagesClose ?? this.imagesClose,
      imagesOpenFailed: imagesOpenFailed ?? this.imagesOpenFailed,
      levelStandard: levelStandard ?? this.levelStandard,
      levelAdvanced: levelAdvanced ?? this.levelAdvanced,
      levelLexomasticon: levelLexomasticon ?? this.levelLexomasticon,
      levelElementary: levelElementary ?? this.levelElementary,
      editorialFlagLabel: editorialFlagLabel ?? this.editorialFlagLabel,
      sectionAwaitingEditorial:
          sectionAwaitingEditorial ?? this.sectionAwaitingEditorial,
      linkUnavailableNotice:
          linkUnavailableNotice ?? this.linkUnavailableNotice,
      trailArrow: trailArrow ?? this.trailArrow,
      accordionSemanticsHint:
          accordionSemanticsHint ?? this.accordionSemanticsHint,
      poetry: poetry ?? this.poetry,
      extrasButton: extrasButton ?? this.extrasButton,
      extrasEmpty: extrasEmpty ?? this.extrasEmpty,
      closestWords: closestWords ?? this.closestWords,
      meaningMatches: meaningMatches ?? this.meaningMatches,
      colour: colour ?? this.colour,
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
