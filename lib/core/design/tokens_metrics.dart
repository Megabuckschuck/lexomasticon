import 'package:flutter/widgets.dart';

import 'package:lexomasticon/core/design/json_readers.dart';

/// Where the Home anchor sits in the Ground Layer.
enum HomeAnchorAlignment { start, center }

/// Gaps and paddings, in logical pixels.
@immutable
class SpacingTokens {
  const SpacingTokens({
    required this.screenHorizontal,
    required this.canopyTop,
    required this.canopyLinkGap,
    required this.canopyFlavourGap,
    required this.titleTaglineGap,
    required this.headerToSearchGapLines,
    required this.searchToNoticeGap,
    required this.searchInnerHorizontal,
    required this.searchIconGap,
    required this.groundHorizontal,
    required this.groundBottom,
    required this.homeIconLabelGap,
  });

  factory SpacingTokens.fromJson(
    Map<String, Object?> json, {
    required SpacingTokens fallback,
  }) {
    return SpacingTokens(
      screenHorizontal: readDouble(
        json,
        'screenHorizontal',
        fallback.screenHorizontal,
      ),
      canopyTop: readDouble(json, 'canopyTop', fallback.canopyTop),
      canopyLinkGap: readDouble(json, 'canopyLinkGap', fallback.canopyLinkGap),
      canopyFlavourGap: readDouble(
        json,
        'canopyFlavourGap',
        fallback.canopyFlavourGap,
      ),
      titleTaglineGap: readDouble(
        json,
        'titleTaglineGap',
        fallback.titleTaglineGap,
      ),
      headerToSearchGapLines: readDouble(
        json,
        'headerToSearchGapLines',
        fallback.headerToSearchGapLines,
      ),
      searchToNoticeGap: readDouble(
        json,
        'searchToNoticeGap',
        fallback.searchToNoticeGap,
      ),
      searchInnerHorizontal: readDouble(
        json,
        'searchInnerHorizontal',
        fallback.searchInnerHorizontal,
      ),
      searchIconGap: readDouble(json, 'searchIconGap', fallback.searchIconGap),
      groundHorizontal: readDouble(
        json,
        'groundHorizontal',
        fallback.groundHorizontal,
      ),
      groundBottom: readDouble(json, 'groundBottom', fallback.groundBottom),
      homeIconLabelGap: readDouble(
        json,
        'homeIconLabelGap',
        fallback.homeIconLabelGap,
      ),
    );
  }

  final double screenHorizontal;
  final double canopyTop;
  final double canopyLinkGap;
  final double canopyFlavourGap;
  final double titleTaglineGap;

  /// The header-to-search gap in body lines (2.0 = "double space").
  final double headerToSearchGapLines;
  final double searchToNoticeGap;
  final double searchInnerHorizontal;
  final double searchIconGap;
  final double groundHorizontal;
  final double groundBottom;
  final double homeIconLabelGap;

  SpacingTokens copyWith({
    double? screenHorizontal,
    double? canopyTop,
    double? canopyLinkGap,
    double? canopyFlavourGap,
    double? titleTaglineGap,
    double? headerToSearchGapLines,
    double? searchToNoticeGap,
    double? searchInnerHorizontal,
    double? searchIconGap,
    double? groundHorizontal,
    double? groundBottom,
    double? homeIconLabelGap,
  }) {
    return SpacingTokens(
      screenHorizontal: screenHorizontal ?? this.screenHorizontal,
      canopyTop: canopyTop ?? this.canopyTop,
      canopyLinkGap: canopyLinkGap ?? this.canopyLinkGap,
      canopyFlavourGap: canopyFlavourGap ?? this.canopyFlavourGap,
      titleTaglineGap: titleTaglineGap ?? this.titleTaglineGap,
      headerToSearchGapLines:
          headerToSearchGapLines ?? this.headerToSearchGapLines,
      searchToNoticeGap: searchToNoticeGap ?? this.searchToNoticeGap,
      searchInnerHorizontal:
          searchInnerHorizontal ?? this.searchInnerHorizontal,
      searchIconGap: searchIconGap ?? this.searchIconGap,
      groundHorizontal: groundHorizontal ?? this.groundHorizontal,
      groundBottom: groundBottom ?? this.groundBottom,
      homeIconLabelGap: homeIconLabelGap ?? this.homeIconLabelGap,
    );
  }
}

/// Component sizes, in logical pixels.
@immutable
class SizeTokens {
  const SizeTokens({
    required this.searchMaxWidth,
    required this.searchHeight,
    required this.searchCornerRadius,
    required this.searchBorderWidth,
    required this.searchFocusedBorderWidth,
    required this.searchIconSize,
    required this.minTapTarget,
    required this.homeIconSize,
    required this.groundHeight,
  });

  factory SizeTokens.fromJson(
    Map<String, Object?> json, {
    required SizeTokens fallback,
  }) {
    return SizeTokens(
      searchMaxWidth: readDouble(
        json,
        'searchMaxWidth',
        fallback.searchMaxWidth,
      ),
      searchHeight: readDouble(json, 'searchHeight', fallback.searchHeight),
      searchCornerRadius: readDouble(
        json,
        'searchCornerRadius',
        fallback.searchCornerRadius,
      ),
      searchBorderWidth: readDouble(
        json,
        'searchBorderWidth',
        fallback.searchBorderWidth,
      ),
      searchFocusedBorderWidth: readDouble(
        json,
        'searchFocusedBorderWidth',
        fallback.searchFocusedBorderWidth,
      ),
      searchIconSize: readDouble(
        json,
        'searchIconSize',
        fallback.searchIconSize,
      ),
      minTapTarget: readDouble(json, 'minTapTarget', fallback.minTapTarget),
      homeIconSize: readDouble(json, 'homeIconSize', fallback.homeIconSize),
      groundHeight: readDouble(json, 'groundHeight', fallback.groundHeight),
    );
  }

  final double searchMaxWidth;
  final double searchHeight;
  final double searchCornerRadius;
  final double searchBorderWidth;
  final double searchFocusedBorderWidth;
  final double searchIconSize;
  final double minTapTarget;
  final double homeIconSize;
  final double groundHeight;

  SizeTokens copyWith({
    double? searchMaxWidth,
    double? searchHeight,
    double? searchCornerRadius,
    double? searchBorderWidth,
    double? searchFocusedBorderWidth,
    double? searchIconSize,
    double? minTapTarget,
    double? homeIconSize,
    double? groundHeight,
  }) {
    return SizeTokens(
      searchMaxWidth: searchMaxWidth ?? this.searchMaxWidth,
      searchHeight: searchHeight ?? this.searchHeight,
      searchCornerRadius: searchCornerRadius ?? this.searchCornerRadius,
      searchBorderWidth: searchBorderWidth ?? this.searchBorderWidth,
      searchFocusedBorderWidth:
          searchFocusedBorderWidth ?? this.searchFocusedBorderWidth,
      searchIconSize: searchIconSize ?? this.searchIconSize,
      minTapTarget: minTapTarget ?? this.minTapTarget,
      homeIconSize: homeIconSize ?? this.homeIconSize,
      groundHeight: groundHeight ?? this.groundHeight,
    );
  }
}

/// Proportions, alignment biases and layout switches.
@immutable
class LayoutTokens {
  const LayoutTokens({
    required this.contentMaxWidth,
    required this.searchWidthFraction,
    required this.titleMaxWidthFraction,
    required this.centerStageBiasPortrait,
    required this.centerStageBiasLandscape,
    required this.homeAnchorAlignment,
    required this.flavourMaxLines,
    required this.maxTextScale,
    required this.reserveNoticeSpace,
  });

  factory LayoutTokens.fromJson(
    Map<String, Object?> json, {
    required LayoutTokens fallback,
  }) {
    return LayoutTokens(
      contentMaxWidth: readDouble(
        json,
        'contentMaxWidth',
        fallback.contentMaxWidth,
      ),
      searchWidthFraction: readDouble(
        json,
        'searchWidthFraction',
        fallback.searchWidthFraction,
        max: 1,
      ),
      titleMaxWidthFraction: readDouble(
        json,
        'titleMaxWidthFraction',
        fallback.titleMaxWidthFraction,
        max: 1,
      ),
      centerStageBiasPortrait: readDouble(
        json,
        'centerStageBiasPortrait',
        fallback.centerStageBiasPortrait,
        min: -1,
        max: 1,
      ),
      centerStageBiasLandscape: readDouble(
        json,
        'centerStageBiasLandscape',
        fallback.centerStageBiasLandscape,
        min: -1,
        max: 1,
      ),
      homeAnchorAlignment: readEnum(
        json,
        'homeAnchorAlignment',
        HomeAnchorAlignment.values,
        fallback.homeAnchorAlignment,
      ),
      flavourMaxLines: readInt(
        json,
        'flavourMaxLines',
        fallback.flavourMaxLines,
        min: 1,
      ),
      maxTextScale: readDouble(
        json,
        'maxTextScale',
        fallback.maxTextScale,
        min: 1,
      ),
      reserveNoticeSpace: readBool(
        json,
        'reserveNoticeSpace',
        fallback.reserveNoticeSpace,
      ),
    );
  }

  /// Caps the stage width (see `DesignConfig.stageWidthFor`).
  final double contentMaxWidth;

  /// Bubble width = min(searchMaxWidth, fraction x stage width).
  final double searchWidthFraction;

  /// Title box width = fraction x stage width.
  final double titleMaxWidthFraction;

  /// Vertical `Alignment.y` of the centre block in portrait (-1 top, 1 bottom).
  final double centerStageBiasPortrait;

  /// Vertical `Alignment.y` of the centre block in landscape.
  final double centerStageBiasLandscape;
  final HomeAnchorAlignment homeAnchorAlignment;
  final int flavourMaxLines;

  /// Upper clamp for the system (Dynamic Type) text scale.
  final double maxTextScale;

  /// Keeps room for the search notice so the stack doesn't jump on submit.
  final bool reserveNoticeSpace;

  LayoutTokens copyWith({
    double? contentMaxWidth,
    double? searchWidthFraction,
    double? titleMaxWidthFraction,
    double? centerStageBiasPortrait,
    double? centerStageBiasLandscape,
    HomeAnchorAlignment? homeAnchorAlignment,
    int? flavourMaxLines,
    double? maxTextScale,
    bool? reserveNoticeSpace,
  }) {
    return LayoutTokens(
      contentMaxWidth: contentMaxWidth ?? this.contentMaxWidth,
      searchWidthFraction: searchWidthFraction ?? this.searchWidthFraction,
      titleMaxWidthFraction:
          titleMaxWidthFraction ?? this.titleMaxWidthFraction,
      centerStageBiasPortrait:
          centerStageBiasPortrait ?? this.centerStageBiasPortrait,
      centerStageBiasLandscape:
          centerStageBiasLandscape ?? this.centerStageBiasLandscape,
      homeAnchorAlignment: homeAnchorAlignment ?? this.homeAnchorAlignment,
      flavourMaxLines: flavourMaxLines ?? this.flavourMaxLines,
      maxTextScale: maxTextScale ?? this.maxTextScale,
      reserveNoticeSpace: reserveNoticeSpace ?? this.reserveNoticeSpace,
    );
  }
}

/// Animation timings. Stored as milliseconds (JSON-friendly), exposed to
/// widgets as [Duration]s.
@immutable
class MotionTokens {
  const MotionTokens({required this.noticeFadeMs, required this.focusBorderMs});

  factory MotionTokens.fromJson(
    Map<String, Object?> json, {
    required MotionTokens fallback,
  }) {
    return MotionTokens(
      noticeFadeMs: readInt(json, 'noticeFadeMs', fallback.noticeFadeMs),
      focusBorderMs: readInt(json, 'focusBorderMs', fallback.focusBorderMs),
    );
  }

  final int noticeFadeMs;
  final int focusBorderMs;

  Duration get noticeFade => Duration(milliseconds: noticeFadeMs);
  Duration get focusBorder => Duration(milliseconds: focusBorderMs);

  MotionTokens copyWith({int? noticeFadeMs, int? focusBorderMs}) {
    return MotionTokens(
      noticeFadeMs: noticeFadeMs ?? this.noticeFadeMs,
      focusBorderMs: focusBorderMs ?? this.focusBorderMs,
    );
  }
}
