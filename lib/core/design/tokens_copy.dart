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
    required this.searchPendingMessage,
    required this.homeLabel,
    required this.homeSemanticsLabel,
    required this.recentWordsLabel,
    required this.recentWordsEmpty,
    required this.entryCounterFormatOne,
    required this.entryCounterFormatMany,
    required this.entryCounterPlaceholder,
    required this.entryCounterSemanticsFormat,
    required this.entryCounterSemanticsFormatOne,
    required this.entryCounterSemanticsPlaceholder,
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
      searchPendingMessage: readString(
        json,
        'searchPendingMessage',
        fallback.searchPendingMessage,
      ),
      homeLabel: readString(json, 'homeLabel', fallback.homeLabel),
      homeSemanticsLabel: readString(
        json,
        'homeSemanticsLabel',
        fallback.homeSemanticsLabel,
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
  final String searchPendingMessage;
  final String homeLabel;
  final String homeSemanticsLabel;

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

  CopyStrings copyWith({
    String? appTitle,
    String? title,
    String? titleSemanticsLabel,
    String? tagline,
    List<CanopyLinkSpec>? canopyLinks,
    String? flavourText,
    String? searchHint,
    String? searchSemanticsLabel,
    String? searchPendingMessage,
    String? homeLabel,
    String? homeSemanticsLabel,
    String? recentWordsLabel,
    String? recentWordsEmpty,
    String? entryCounterFormatOne,
    String? entryCounterFormatMany,
    String? entryCounterPlaceholder,
    String? entryCounterSemanticsFormat,
    String? entryCounterSemanticsFormatOne,
    String? entryCounterSemanticsPlaceholder,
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
      searchPendingMessage: searchPendingMessage ?? this.searchPendingMessage,
      homeLabel: homeLabel ?? this.homeLabel,
      homeSemanticsLabel: homeSemanticsLabel ?? this.homeSemanticsLabel,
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
