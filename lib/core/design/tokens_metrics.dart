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
    required this.entryTop,
    required this.entryTitleGap,
    required this.entryBlockGap,
    required this.familyBoxPadding,
    required this.suggestionGap,
    required this.buttonPaddingH,
    required this.paragraphGap,
    required this.listIndent,
    required this.sectionHeadingGap,
    required this.chipGap,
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
      entryTop: readDouble(json, 'entryTop', fallback.entryTop),
      entryTitleGap: readDouble(json, 'entryTitleGap', fallback.entryTitleGap),
      entryBlockGap: readDouble(json, 'entryBlockGap', fallback.entryBlockGap),
      familyBoxPadding: readDouble(
        json,
        'familyBoxPadding',
        fallback.familyBoxPadding,
      ),
      suggestionGap: readDouble(json, 'suggestionGap', fallback.suggestionGap),
      buttonPaddingH: readDouble(
        json,
        'buttonPaddingH',
        fallback.buttonPaddingH,
      ),
      paragraphGap: readDouble(json, 'paragraphGap', fallback.paragraphGap),
      listIndent: readDouble(json, 'listIndent', fallback.listIndent),
      sectionHeadingGap: readDouble(
        json,
        'sectionHeadingGap',
        fallback.sectionHeadingGap,
      ),
      chipGap: readDouble(json, 'chipGap', fallback.chipGap),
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
  final double entryTop;
  final double entryTitleGap;
  final double entryBlockGap;
  final double familyBoxPadding;
  final double suggestionGap;

  /// Left/right padding inside text buttons (sets the pressed highlight).
  final double buttonPaddingH;

  /// Between paragraphs and list items in an entry section.
  final double paragraphGap;

  /// Indent per list level, bullet included.
  final double listIndent;

  /// Section heading to its text.
  final double sectionHeadingGap;

  /// Between words in link rows and the Continuum Trail, across and down.
  final double chipGap;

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
    double? entryTop,
    double? entryTitleGap,
    double? entryBlockGap,
    double? familyBoxPadding,
    double? suggestionGap,
    double? buttonPaddingH,
    double? paragraphGap,
    double? listIndent,
    double? sectionHeadingGap,
    double? chipGap,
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
      entryTop: entryTop ?? this.entryTop,
      entryTitleGap: entryTitleGap ?? this.entryTitleGap,
      entryBlockGap: entryBlockGap ?? this.entryBlockGap,
      familyBoxPadding: familyBoxPadding ?? this.familyBoxPadding,
      suggestionGap: suggestionGap ?? this.suggestionGap,
      buttonPaddingH: buttonPaddingH ?? this.buttonPaddingH,
      paragraphGap: paragraphGap ?? this.paragraphGap,
      listIndent: listIndent ?? this.listIndent,
      sectionHeadingGap: sectionHeadingGap ?? this.sectionHeadingGap,
      chipGap: chipGap ?? this.chipGap,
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
    required this.exitIconSize,
    required this.recentMenuShiftX,
    required this.recentMenuLift,
    required this.recentItemHeight,
    required this.groundHeight,
    required this.familyBoxBorderWidth,
    required this.familyBoxCornerRadius,
    required this.accordionIconSize,
    required this.extrasCardEdgeWidth,
    required this.predictionRowHeight,
    required this.predictionsMaxHeight,
    required this.swatchWidth,
    required this.swatchHeight,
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
      exitIconSize: readDouble(json, 'exitIconSize', fallback.exitIconSize),
      recentMenuShiftX: readDouble(
        json,
        'recentMenuShiftX',
        fallback.recentMenuShiftX,
      ),
      recentMenuLift: readDouble(
        json,
        'recentMenuLift',
        fallback.recentMenuLift,
      ),
      recentItemHeight: readDouble(
        json,
        'recentItemHeight',
        fallback.recentItemHeight,
      ),
      groundHeight: readDouble(json, 'groundHeight', fallback.groundHeight),
      familyBoxBorderWidth: readDouble(
        json,
        'familyBoxBorderWidth',
        fallback.familyBoxBorderWidth,
      ),
      familyBoxCornerRadius: readDouble(
        json,
        'familyBoxCornerRadius',
        fallback.familyBoxCornerRadius,
      ),
      accordionIconSize: readDouble(
        json,
        'accordionIconSize',
        fallback.accordionIconSize,
      ),
      extrasCardEdgeWidth: readDouble(
        json,
        'extrasCardEdgeWidth',
        fallback.extrasCardEdgeWidth,
      ),
      predictionRowHeight: readDouble(
        json,
        'predictionRowHeight',
        fallback.predictionRowHeight,
      ),
      predictionsMaxHeight: readDouble(
        json,
        'predictionsMaxHeight',
        fallback.predictionsMaxHeight,
      ),
      swatchWidth: readDouble(json, 'swatchWidth', fallback.swatchWidth),
      swatchHeight: readDouble(json, 'swatchHeight', fallback.swatchHeight),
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

  /// The X exit button on pages above home.
  final double exitIconSize;

  /// Recent Words menu: how far right of the history button it opens, and
  /// the gap between it and the button below it.
  final double recentMenuShiftX;
  final double recentMenuLift;

  /// Height of each word row in the Recent History menu.
  final double recentItemHeight;
  final double groundHeight;
  final double familyBoxBorderWidth;
  final double familyBoxCornerRadius;

  /// The chevron on a folded section.
  final double accordionIconSize;

  /// The coloured left edge of each card on the Extras page.
  final double extrasCardEdgeWidth;

  /// One word row in the search drop-down.
  final double predictionRowHeight;

  /// Tallest the search drop-down gets.
  final double predictionsMaxHeight;

  /// One Colour Search swatch; the five result swatches are twice this.
  final double swatchWidth;

  /// Height of a Colour Search swatch.
  final double swatchHeight;

  SizeTokens copyWith({
    double? searchMaxWidth,
    double? searchHeight,
    double? searchCornerRadius,
    double? searchBorderWidth,
    double? searchFocusedBorderWidth,
    double? searchIconSize,
    double? minTapTarget,
    double? homeIconSize,
    double? exitIconSize,
    double? recentMenuShiftX,
    double? recentMenuLift,
    double? recentItemHeight,
    double? groundHeight,
    double? familyBoxBorderWidth,
    double? familyBoxCornerRadius,
    double? accordionIconSize,
    double? extrasCardEdgeWidth,
    double? predictionRowHeight,
    double? predictionsMaxHeight,
    double? swatchWidth,
    double? swatchHeight,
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
      exitIconSize: exitIconSize ?? this.exitIconSize,
      recentMenuShiftX: recentMenuShiftX ?? this.recentMenuShiftX,
      recentMenuLift: recentMenuLift ?? this.recentMenuLift,
      recentItemHeight: recentItemHeight ?? this.recentItemHeight,
      groundHeight: groundHeight ?? this.groundHeight,
      familyBoxBorderWidth: familyBoxBorderWidth ?? this.familyBoxBorderWidth,
      familyBoxCornerRadius:
          familyBoxCornerRadius ?? this.familyBoxCornerRadius,
      accordionIconSize: accordionIconSize ?? this.accordionIconSize,
      extrasCardEdgeWidth: extrasCardEdgeWidth ?? this.extrasCardEdgeWidth,
      predictionRowHeight: predictionRowHeight ?? this.predictionRowHeight,
      predictionsMaxHeight: predictionsMaxHeight ?? this.predictionsMaxHeight,
      swatchWidth: swatchWidth ?? this.swatchWidth,
      swatchHeight: swatchHeight ?? this.swatchHeight,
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
    required this.suggestionLimit,
    required this.imageCount,
    required this.imageTitleMaxLines,
    required this.recentWordsMax,
    required this.predictiveFrom,
    required this.predictiveCount,
    required this.predictiveBefore,
    required this.predictiveMeanings,
    required this.predictiveTitleMinHeight,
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
      suggestionLimit: readInt(
        json,
        'suggestionLimit',
        fallback.suggestionLimit,
        min: 0,
      ),
      imageCount: readInt(json, 'imageCount', fallback.imageCount, min: 1),
      recentWordsMax: readInt(
        json,
        'recentWordsMax',
        fallback.recentWordsMax,
        min: 1,
      ),
      predictiveFrom: readInt(
        json,
        'predictiveFrom',
        fallback.predictiveFrom,
        min: 1,
      ),
      predictiveCount: readInt(
        json,
        'predictiveCount',
        fallback.predictiveCount,
        min: 1,
      ),
      predictiveBefore: readInt(
        json,
        'predictiveBefore',
        fallback.predictiveBefore,
        min: 0,
      ),
      predictiveMeanings: readInt(
        json,
        'predictiveMeanings',
        fallback.predictiveMeanings,
        min: 0,
      ),
      predictiveTitleMinHeight: readDouble(
        json,
        'predictiveTitleMinHeight',
        fallback.predictiveTitleMinHeight,
      ),
      imageTitleMaxLines: readInt(
        json,
        'imageTitleMaxLines',
        fallback.imageTitleMaxLines,
        min: 1,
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

  /// How many words a missed search suggests (0 = none).
  final int suggestionLimit;

  /// How many pictures See Images shows (Brave returns at most 100).
  final int imageCount;

  /// How many words Recent History keeps.
  final int recentWordsMax;

  /// Letters typed before the search drop-down opens.
  final int predictiveFrom;

  /// Words the drop-down lists in all, the closest one included.
  final int predictiveCount;

  /// How many of those come before the closest word.
  final int predictiveBefore;

  /// Words listed under "In the meaning".
  final int predictiveMeanings;

  /// Below this page height the title makes way for the drop-down.
  final double predictiveTitleMinHeight;

  /// Lines of page title under each See Images picture.
  final int imageTitleMaxLines;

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
    int? suggestionLimit,
    int? imageCount,
    int? imageTitleMaxLines,
    int? recentWordsMax,
    int? predictiveFrom,
    int? predictiveCount,
    int? predictiveBefore,
    int? predictiveMeanings,
    double? predictiveTitleMinHeight,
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
      suggestionLimit: suggestionLimit ?? this.suggestionLimit,
      imageCount: imageCount ?? this.imageCount,
      imageTitleMaxLines: imageTitleMaxLines ?? this.imageTitleMaxLines,
      recentWordsMax: recentWordsMax ?? this.recentWordsMax,
      predictiveFrom: predictiveFrom ?? this.predictiveFrom,
      predictiveCount: predictiveCount ?? this.predictiveCount,
      predictiveBefore: predictiveBefore ?? this.predictiveBefore,
      predictiveMeanings: predictiveMeanings ?? this.predictiveMeanings,
      predictiveTitleMinHeight:
          predictiveTitleMinHeight ?? this.predictiveTitleMinHeight,
    );
  }
}

/// Animation timings. Stored as milliseconds (JSON-friendly), exposed to
/// widgets as [Duration]s.
@immutable
class MotionTokens {
  const MotionTokens({
    required this.noticeFadeMs,
    required this.focusBorderMs,
    required this.pageTransitionMs,
    required this.linkNoticeMs,
  });

  factory MotionTokens.fromJson(
    Map<String, Object?> json, {
    required MotionTokens fallback,
  }) {
    return MotionTokens(
      noticeFadeMs: readInt(json, 'noticeFadeMs', fallback.noticeFadeMs),
      focusBorderMs: readInt(json, 'focusBorderMs', fallback.focusBorderMs),
      pageTransitionMs: readInt(
        json,
        'pageTransitionMs',
        fallback.pageTransitionMs,
      ),
      linkNoticeMs: readInt(json, 'linkNoticeMs', fallback.linkNoticeMs),
    );
  }

  final int noticeFadeMs;
  final int focusBorderMs;

  /// Opening an entry page (and going back).
  final int pageTransitionMs;

  Duration get noticeFade => Duration(milliseconds: noticeFadeMs);
  Duration get focusBorder => Duration(milliseconds: focusBorderMs);
  Duration get pageTransition => Duration(milliseconds: pageTransitionMs);

  /// How long the 'No entry for …' notice stays, in milliseconds.
  final int linkNoticeMs;

  Duration get linkNotice => Duration(milliseconds: linkNoticeMs);

  MotionTokens copyWith({
    int? noticeFadeMs,
    int? focusBorderMs,
    int? pageTransitionMs,
    int? linkNoticeMs,
  }) {
    return MotionTokens(
      noticeFadeMs: noticeFadeMs ?? this.noticeFadeMs,
      focusBorderMs: focusBorderMs ?? this.focusBorderMs,
      pageTransitionMs: pageTransitionMs ?? this.pageTransitionMs,
      linkNoticeMs: linkNoticeMs ?? this.linkNoticeMs,
    );
  }
}
