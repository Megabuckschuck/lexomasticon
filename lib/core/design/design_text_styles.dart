import 'package:flutter/widgets.dart';

import 'package:lexomasticon/core/design/design_config.dart';

/// Text styles derived from a [DesignConfig]. No values of its own.
///
/// [canopyLink] and [homeLabel] deliberately carry no colour: they sit inside
/// `TextButton`s, whose foreground colour comes from the theme
/// (`colors.textSecondary`).
@immutable
class DesignTextStyles {
  const DesignTextStyles(this.config);

  final DesignConfig config;

  TextStyle get title {
    final t = config.typography;
    return TextStyle(
      fontFamily: t.fontFamily,
      fontSize: t.titleFontSize,
      fontWeight: t.titleFontWeight,
      letterSpacing: config.titleTrackingPx,
      height: t.titleLineHeight,
      color: config.colors.textPrimary,
    );
  }

  TextStyle get tagline {
    final t = config.typography;
    return TextStyle(
      fontFamily: t.fontFamily,
      fontSize: t.taglineFontSize,
      fontWeight: t.taglineFontWeight,
      fontStyle: t.taglineItalic ? FontStyle.italic : FontStyle.normal,
      letterSpacing: t.taglineTrackingEm * t.taglineFontSize,
      height: t.taglineLineHeight,
      color: config.accentColor,
    );
  }

  TextStyle get canopyLink {
    final t = config.typography;
    return TextStyle(
      fontFamily: t.fontFamily,
      fontSize: t.canopyLinkFontSize,
      fontWeight: t.canopyLinkFontWeight,
      letterSpacing: t.canopyLinkTrackingEm * t.canopyLinkFontSize,
      height: t.bodyLineHeight,
    );
  }

  TextStyle get flavour {
    final t = config.typography;
    return TextStyle(
      fontFamily: t.fontFamily,
      fontSize: t.flavourFontSize,
      fontStyle: t.flavourItalic ? FontStyle.italic : FontStyle.normal,
      height: t.bodyLineHeight,
      color: config.colors.textMuted,
    );
  }

  TextStyle get searchInput {
    final t = config.typography;
    return TextStyle(
      fontFamily: t.fontFamily,
      fontSize: t.searchFontSize,
      height: t.bodyLineHeight,
      color: config.colors.textPrimary,
    );
  }

  TextStyle get searchHint =>
      searchInput.copyWith(color: config.colors.textMuted);

  TextStyle get notice {
    final t = config.typography;
    return TextStyle(
      fontFamily: t.fontFamily,
      fontSize: t.noticeFontSize,
      height: t.bodyLineHeight,
      color: config.colors.textMuted,
    );
  }

  TextStyle get swatchCode =>
      notice.copyWith(fontSize: config.typography.swatchCodeFontSize);

  TextStyle get homeLabel {
    final t = config.typography;
    return TextStyle(
      fontFamily: t.fontFamily,
      fontSize: t.homeLabelFontSize,
      fontWeight: t.homeLabelFontWeight,
      height: t.bodyLineHeight,
    );
  }

  TextStyle get counter {
    final t = config.typography;
    return TextStyle(
      fontFamily: t.fontFamily,
      fontSize: t.counterFontSize,
      height: t.bodyLineHeight,
      color: config.colors.textMuted,
      fontFeatures: t.counterTabularFigures
          ? const <FontFeature>[FontFeature.tabularFigures()]
          : null,
    );
  }

  TextStyle get entryTitle {
    final t = config.typography;
    return TextStyle(
      fontFamily: t.fontFamily,
      fontSize: t.entryTitleFontSize,
      fontWeight: t.entryTitleFontWeight,
      height: t.titleLineHeight,
      color: config.colors.textPrimary,
    );
  }

  /// Entry body text: definition and Related Entries words.
  TextStyle get entryBody {
    final t = config.typography;
    return TextStyle(
      fontFamily: t.fontFamily,
      fontSize: t.entryBodyFontSize,
      height: t.bodyLineHeight,
      color: config.colors.textPrimary,
    );
  }

  /// Part-of-speech line and the definition / Related Entries labels.
  TextStyle get entryMeta =>
      entryBody.copyWith(color: config.colors.textSecondary);

  /// The entry word that opens the definition: bold, brighter crimson, with
  /// the tagline's italic setting.
  TextStyle get entryHeadword => entryBody.copyWith(
    color: config.colors.entryHeadword,
    fontWeight: config.typography.entryHeadwordFontWeight,
    fontStyle: config.typography.taglineItalic
        ? FontStyle.italic
        : FontStyle.normal,
  );

  /// The "Definition not yet written." placeholder.
  TextStyle get entryMissing =>
      entryBody.copyWith(color: config.colors.textMuted);

  /// Bold words inside an entry section.
  TextStyle get entryStrong =>
      entryBody.copyWith(fontWeight: config.typography.entryStrongFontWeight);

  /// A wiki-link to a word in the library: tappable, underlined.
  TextStyle get entryLink => entryBody.copyWith(
    color: config.colors.entryLink,
    decoration: TextDecoration.underline,
    decorationColor: config.colors.entryLink,
  );

  /// A wiki-link to a word with no file yet: dimmed; a tap only explains.
  TextStyle get entryLinkMissing =>
      entryBody.copyWith(color: config.colors.textMuted);

  /// With The Works section headings.
  TextStyle get sectionHeading {
    final t = config.typography;
    return entryBody.copyWith(
      fontSize: t.sectionHeadingFontSize,
      fontWeight: t.sectionHeadingFontWeight,
      color: config.colors.textSecondary,
    );
  }

  /// A labelled row's label (Definitions Matrix, Usage, Translations).
  TextStyle get rowLabel =>
      entryMeta.copyWith(fontWeight: config.typography.entryStrongFontWeight);

  /// The Editorial Flag badge text.
  TextStyle get editorialFlag => notice.copyWith(
    color: config.accentColor,
    fontWeight: config.typography.entryStrongFontWeight,
  );
}
