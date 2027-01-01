import 'package:flutter/widgets.dart';

import 'package:lexomasticon/core/design/json_readers.dart';

/// Every colour on the canvas. JSON colours are `#RRGGBB` only; alpha lives
/// in the `*Opacity` tokens.
@immutable
class ColorTokens {
  const ColorTokens({
    required this.background,
    required this.surface,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.familyBoxBorder,
    required this.entryHeadword,
    required this.menuBorder,
    required this.accentCrimson,
    required this.accentPurple,
    required this.focusRingOpacity,
    required this.selectionOpacity,
    required this.pressedOverlayOpacity,
    required this.navDisabled,
    required this.entryLink,
  });

  factory ColorTokens.fromJson(
    Map<String, Object?> json, {
    required ColorTokens fallback,
  }) {
    return ColorTokens(
      background: readColor(json, 'background', fallback.background),
      surface: readColor(json, 'surface', fallback.surface),
      border: readColor(json, 'border', fallback.border),
      textPrimary: readColor(json, 'textPrimary', fallback.textPrimary),
      textSecondary: readColor(json, 'textSecondary', fallback.textSecondary),
      textMuted: readColor(json, 'textMuted', fallback.textMuted),
      accentCrimson: readColor(json, 'accentCrimson', fallback.accentCrimson),
      accentPurple: readColor(json, 'accentPurple', fallback.accentPurple),
      focusRingOpacity: readDouble(
        json,
        'focusRingOpacity',
        fallback.focusRingOpacity,
        max: 1,
      ),
      selectionOpacity: readDouble(
        json,
        'selectionOpacity',
        fallback.selectionOpacity,
        max: 1,
      ),
      pressedOverlayOpacity: readDouble(
        json,
        'pressedOverlayOpacity',
        fallback.pressedOverlayOpacity,
        max: 1,
      ),
      familyBoxBorder: readColor(
        json,
        'familyBoxBorder',
        fallback.familyBoxBorder,
      ),
      entryHeadword: readColor(json, 'entryHeadword', fallback.entryHeadword),
      menuBorder: readColor(json, 'menuBorder', fallback.menuBorder),
      navDisabled: readColor(json, 'navDisabled', fallback.navDisabled),
      entryLink: readColor(json, 'entryLink', fallback.entryLink),
    );
  }

  final Color background;
  final Color surface;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  /// The Related Entries box outline.
  final Color familyBoxBorder;

  /// The crimson word that opens each entry's definition (brighter than the
  /// accent, for contrast on the dark background).
  final Color entryHeadword;

  /// Outline of dropdown menus (Recent Words), so they stand off the page.
  final Color menuBorder;
  final Color accentCrimson;
  final Color accentPurple;
  final double focusRingOpacity;
  final double selectionOpacity;
  final double pressedOverlayOpacity;

  /// A greyed-out < or > (nothing to go back or forward to).
  final Color navDisabled;

  /// A wiki-link to a word in the library.
  final Color entryLink;

  /// A Colour Search swatch, from its ARGB value.
  Color swatch(int argb) => Color(argb);

  /// Share of a result swatch's width the sample text may fill, which keeps it
  /// on the plain middle of [glossGradient].
  static const double sampleWidth = 0.5;

  /// His "glossy version", at his 135 degrees but stronger than his file's
  /// 0.4 white to 0.2 black, which didn't read as gloss (client, 30 Dec).
  LinearGradient get glossGradient => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    // A bright sheen with a clear edge, the plain colour where the sample text
    // stands (so it stays readable), then shade.
    colors: <Color>[
      Color(0xB3FFFFFF),
      Color(0x59FFFFFF),
      Color(0x00FFFFFF),
      Color(0x00000000),
      Color(0x73000000),
    ],
    stops: <double>[0, 0.25, 0.26, 0.74, 1],
  );

  ColorTokens copyWith({
    Color? background,
    Color? surface,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? familyBoxBorder,
    Color? entryHeadword,
    Color? menuBorder,
    Color? accentCrimson,
    Color? accentPurple,
    double? focusRingOpacity,
    double? selectionOpacity,
    double? pressedOverlayOpacity,
    Color? navDisabled,
    Color? entryLink,
  }) {
    return ColorTokens(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      accentCrimson: accentCrimson ?? this.accentCrimson,
      accentPurple: accentPurple ?? this.accentPurple,
      focusRingOpacity: focusRingOpacity ?? this.focusRingOpacity,
      selectionOpacity: selectionOpacity ?? this.selectionOpacity,
      pressedOverlayOpacity:
          pressedOverlayOpacity ?? this.pressedOverlayOpacity,
      familyBoxBorder: familyBoxBorder ?? this.familyBoxBorder,
      entryHeadword: entryHeadword ?? this.entryHeadword,
      menuBorder: menuBorder ?? this.menuBorder,
      navDisabled: navDisabled ?? this.navDisabled,
      entryLink: entryLink ?? this.entryLink,
    );
  }
}

/// Font sizes, weights, tracking and line heights. Tracking values are in
/// em (multiples of the font size). Weights are 100..900 in JSON.
@immutable
class TypographyTokens {
  const TypographyTokens({
    required this.fontFamily,
    required this.bodyFontSize,
    required this.bodyLineHeight,
    required this.titleFontSize,
    required this.titleFontWeight,
    required this.titleTrackingEm,
    required this.titleLineHeight,
    required this.titleUppercase,
    required this.taglineFontSize,
    required this.taglineFontWeight,
    required this.taglineItalic,
    required this.taglineLineHeight,
    required this.taglineTrackingEm,
    required this.canopyLinkFontSize,
    required this.canopyLinkFontWeight,
    required this.canopyLinkTrackingEm,
    required this.flavourFontSize,
    required this.flavourItalic,
    required this.searchFontSize,
    required this.noticeFontSize,
    required this.swatchCodeFontSize,
    required this.homeLabelFontSize,
    required this.homeLabelFontWeight,
    required this.counterFontSize,
    required this.counterTabularFigures,
    required this.entryTitleFontSize,
    required this.entryTitleFontWeight,
    required this.entryHeadwordFontWeight,
    required this.entryBodyFontSize,
    required this.entryStrongFontWeight,
    required this.sectionHeadingFontSize,
    required this.sectionHeadingFontWeight,
  });

  factory TypographyTokens.fromJson(
    Map<String, Object?> json, {
    required TypographyTokens fallback,
  }) {
    return TypographyTokens(
      fontFamily: readNullableString(json, 'fontFamily', fallback.fontFamily),
      bodyFontSize: readDouble(json, 'bodyFontSize', fallback.bodyFontSize),
      bodyLineHeight: readDouble(
        json,
        'bodyLineHeight',
        fallback.bodyLineHeight,
      ),
      titleFontSize: readDouble(json, 'titleFontSize', fallback.titleFontSize),
      titleFontWeight: readFontWeight(
        json,
        'titleFontWeight',
        fallback.titleFontWeight,
      ),
      titleTrackingEm: readDouble(
        json,
        'titleTrackingEm',
        fallback.titleTrackingEm,
        min: -1,
      ),
      titleLineHeight: readDouble(
        json,
        'titleLineHeight',
        fallback.titleLineHeight,
      ),
      titleUppercase: readBool(json, 'titleUppercase', fallback.titleUppercase),
      taglineFontSize: readDouble(
        json,
        'taglineFontSize',
        fallback.taglineFontSize,
      ),
      taglineFontWeight: readFontWeight(
        json,
        'taglineFontWeight',
        fallback.taglineFontWeight,
      ),
      taglineItalic: readBool(json, 'taglineItalic', fallback.taglineItalic),
      taglineLineHeight: readDouble(
        json,
        'taglineLineHeight',
        fallback.taglineLineHeight,
      ),
      taglineTrackingEm: readDouble(
        json,
        'taglineTrackingEm',
        fallback.taglineTrackingEm,
        min: -1,
      ),
      canopyLinkFontSize: readDouble(
        json,
        'canopyLinkFontSize',
        fallback.canopyLinkFontSize,
      ),
      canopyLinkFontWeight: readFontWeight(
        json,
        'canopyLinkFontWeight',
        fallback.canopyLinkFontWeight,
      ),
      canopyLinkTrackingEm: readDouble(
        json,
        'canopyLinkTrackingEm',
        fallback.canopyLinkTrackingEm,
        min: -1,
      ),
      flavourFontSize: readDouble(
        json,
        'flavourFontSize',
        fallback.flavourFontSize,
      ),
      flavourItalic: readBool(json, 'flavourItalic', fallback.flavourItalic),
      searchFontSize: readDouble(
        json,
        'searchFontSize',
        fallback.searchFontSize,
      ),
      noticeFontSize: readDouble(
        json,
        'noticeFontSize',
        fallback.noticeFontSize,
      ),
      swatchCodeFontSize: readDouble(
        json,
        'swatchCodeFontSize',
        fallback.swatchCodeFontSize,
      ),
      homeLabelFontSize: readDouble(
        json,
        'homeLabelFontSize',
        fallback.homeLabelFontSize,
      ),
      homeLabelFontWeight: readFontWeight(
        json,
        'homeLabelFontWeight',
        fallback.homeLabelFontWeight,
      ),
      counterFontSize: readDouble(
        json,
        'counterFontSize',
        fallback.counterFontSize,
      ),
      counterTabularFigures: readBool(
        json,
        'counterTabularFigures',
        fallback.counterTabularFigures,
      ),
      entryTitleFontSize: readDouble(
        json,
        'entryTitleFontSize',
        fallback.entryTitleFontSize,
      ),
      entryTitleFontWeight: readFontWeight(
        json,
        'entryTitleFontWeight',
        fallback.entryTitleFontWeight,
      ),
      entryHeadwordFontWeight: readFontWeight(
        json,
        'entryHeadwordFontWeight',
        fallback.entryHeadwordFontWeight,
      ),
      entryBodyFontSize: readDouble(
        json,
        'entryBodyFontSize',
        fallback.entryBodyFontSize,
      ),
      entryStrongFontWeight: readFontWeight(
        json,
        'entryStrongFontWeight',
        fallback.entryStrongFontWeight,
      ),
      sectionHeadingFontSize: readDouble(
        json,
        'sectionHeadingFontSize',
        fallback.sectionHeadingFontSize,
      ),
      sectionHeadingFontWeight: readFontWeight(
        json,
        'sectionHeadingFontWeight',
        fallback.sectionHeadingFontWeight,
      ),
    );
  }

  /// `null` = the platform system font (SF Pro on iPad).
  final String? fontFamily;
  final double bodyFontSize;
  final double bodyLineHeight;
  final double titleFontSize;
  final FontWeight titleFontWeight;
  final double titleTrackingEm;
  final double titleLineHeight;
  final bool titleUppercase;
  final double taglineFontSize;
  final FontWeight taglineFontWeight;
  final bool taglineItalic;
  final double taglineLineHeight;
  final double taglineTrackingEm;
  final double canopyLinkFontSize;
  final FontWeight canopyLinkFontWeight;
  final double canopyLinkTrackingEm;
  final double flavourFontSize;
  final bool flavourItalic;
  final double searchFontSize;
  final double noticeFontSize;

  /// Hexcode and RGB code under a Colour Search swatch.
  final double swatchCodeFontSize;
  final double homeLabelFontSize;
  final FontWeight homeLabelFontWeight;
  final double counterFontSize;
  final bool counterTabularFigures;

  /// Entry page: the word title.
  final double entryTitleFontSize;
  final FontWeight entryTitleFontWeight;
  final FontWeight entryHeadwordFontWeight;

  /// Entry page: part of speech, definition and Related Entries.
  final double entryBodyFontSize;

  /// Note: `fontFamily` cannot be reset to `null` through `copyWith`; build a
  /// new [TypographyTokens] for that.
  /// Bold text inside entry sections.
  final FontWeight entryStrongFontWeight;

  /// With The Works section headings.
  final double sectionHeadingFontSize;

  final FontWeight sectionHeadingFontWeight;

  TypographyTokens copyWith({
    String? fontFamily,
    double? bodyFontSize,
    double? bodyLineHeight,
    double? titleFontSize,
    FontWeight? titleFontWeight,
    double? titleTrackingEm,
    double? titleLineHeight,
    bool? titleUppercase,
    double? taglineFontSize,
    FontWeight? taglineFontWeight,
    bool? taglineItalic,
    double? taglineLineHeight,
    double? taglineTrackingEm,
    double? canopyLinkFontSize,
    FontWeight? canopyLinkFontWeight,
    double? canopyLinkTrackingEm,
    double? flavourFontSize,
    bool? flavourItalic,
    double? searchFontSize,
    double? noticeFontSize,
    double? swatchCodeFontSize,
    double? homeLabelFontSize,
    FontWeight? homeLabelFontWeight,
    double? counterFontSize,
    bool? counterTabularFigures,
    double? entryTitleFontSize,
    FontWeight? entryTitleFontWeight,
    FontWeight? entryHeadwordFontWeight,
    double? entryBodyFontSize,
    FontWeight? entryStrongFontWeight,
    double? sectionHeadingFontSize,
    FontWeight? sectionHeadingFontWeight,
  }) {
    return TypographyTokens(
      fontFamily: fontFamily ?? this.fontFamily,
      bodyFontSize: bodyFontSize ?? this.bodyFontSize,
      bodyLineHeight: bodyLineHeight ?? this.bodyLineHeight,
      titleFontSize: titleFontSize ?? this.titleFontSize,
      titleFontWeight: titleFontWeight ?? this.titleFontWeight,
      titleTrackingEm: titleTrackingEm ?? this.titleTrackingEm,
      titleLineHeight: titleLineHeight ?? this.titleLineHeight,
      titleUppercase: titleUppercase ?? this.titleUppercase,
      taglineFontSize: taglineFontSize ?? this.taglineFontSize,
      taglineFontWeight: taglineFontWeight ?? this.taglineFontWeight,
      taglineItalic: taglineItalic ?? this.taglineItalic,
      taglineLineHeight: taglineLineHeight ?? this.taglineLineHeight,
      taglineTrackingEm: taglineTrackingEm ?? this.taglineTrackingEm,
      canopyLinkFontSize: canopyLinkFontSize ?? this.canopyLinkFontSize,
      canopyLinkFontWeight: canopyLinkFontWeight ?? this.canopyLinkFontWeight,
      canopyLinkTrackingEm: canopyLinkTrackingEm ?? this.canopyLinkTrackingEm,
      flavourFontSize: flavourFontSize ?? this.flavourFontSize,
      flavourItalic: flavourItalic ?? this.flavourItalic,
      searchFontSize: searchFontSize ?? this.searchFontSize,
      noticeFontSize: noticeFontSize ?? this.noticeFontSize,
      swatchCodeFontSize: swatchCodeFontSize ?? this.swatchCodeFontSize,
      homeLabelFontSize: homeLabelFontSize ?? this.homeLabelFontSize,
      homeLabelFontWeight: homeLabelFontWeight ?? this.homeLabelFontWeight,
      counterFontSize: counterFontSize ?? this.counterFontSize,
      counterTabularFigures:
          counterTabularFigures ?? this.counterTabularFigures,
      entryTitleFontSize: entryTitleFontSize ?? this.entryTitleFontSize,
      entryTitleFontWeight: entryTitleFontWeight ?? this.entryTitleFontWeight,
      entryHeadwordFontWeight:
          entryHeadwordFontWeight ?? this.entryHeadwordFontWeight,
      entryBodyFontSize: entryBodyFontSize ?? this.entryBodyFontSize,
      entryStrongFontWeight:
          entryStrongFontWeight ?? this.entryStrongFontWeight,
      sectionHeadingFontSize:
          sectionHeadingFontSize ?? this.sectionHeadingFontSize,
      sectionHeadingFontWeight:
          sectionHeadingFontWeight ?? this.sectionHeadingFontWeight,
    );
  }
}
