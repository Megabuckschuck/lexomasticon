// This file is the control panel. Change a value here; a new build shows it.
//
// Every word, size, gap and colour on the canvas comes from
// `kDefaultDesignConfig` below. The screens themselves contain no visual
// values. See docs/SETTINGS_GUIDE.md for a map of which setting controls
// which element.
//
// To change only a few values without editing this file, put them in
// assets/config/design_overrides.json (for example {"accent": "purple"}), or
// use the in-app Design Panel (long-press the title) on the iPad.

import 'package:flutter/material.dart';

import 'package:lexomasticon/core/design/design_config.dart';
import 'package:lexomasticon/core/design/tokens_copy.dart';
import 'package:lexomasticon/core/design/tokens_metrics.dart';
import 'package:lexomasticon/core/design/tokens_visual.dart';

const DesignConfig kDefaultDesignConfig = DesignConfig(
  // A. Colours. The accent is ONE switch: crimson (default) or purple.
  accent: AccentChoice.crimson,
  colors: ColorTokens(
    background: Color(0xFF1C1F24), // dark slate-charcoal canvas
    surface: Color(0xFF262A31), // search bubble fill
    border: Color(0xFF3A3F47), // idle search bubble border
    textPrimary: Color(0xFFE6E4DF), // title, search input (off-white)
    textSecondary: Color(0xFFB4B8BE), // canopy links, Home (silver)
    textMuted: Color(0xFF8C9199), // flavour text, counter, notice
    familyBoxBorder: Color(0xFF3A3F47), // Related Entries box outline
    entryHeadword: Color(0xFFEF5A5F), // brighter crimson, 4.96:1 on background
    menuBorder: Color(0xFF6B717C), // Recent Words menu outline
    navDisabled: Color(0xFF4A4F57), // greyed-out < or >
    entryLink: Color(0xFFFF7A73), // a word in the library (soft crimson)
    accentCrimson: Color(0xFFC2414B), // muted crimson
    accentPurple: Color(0xFF8B6CEF), // Obsidian-like purple alternative
    focusRingOpacity: 1.0,
    selectionOpacity: 0.35,
    pressedOverlayOpacity: 0.08,
  ),

  // B-I. Typography. fontFamily null = system font (SF Pro on iPad).
  typography: TypographyTokens(
    fontFamily: null,
    bodyFontSize: 18.0,
    bodyLineHeight: 1.5,
    titleFontSize: 52.0,
    titleFontWeight: FontWeight.w700,
    titleTrackingEm: 0.45, // "double character tracking"
    titleLineHeight: 1.0,
    titleUppercase: true,
    taglineFontSize: 24.0, // job post says "Size 6"; 24 is readable
    taglineFontWeight: FontWeight.w400,
    taglineItalic: true,
    taglineLineHeight: 1.2,
    taglineTrackingEm: 0.0,
    canopyLinkFontSize: 15.0,
    canopyLinkFontWeight: FontWeight.w500,
    canopyLinkTrackingEm: 0.02,
    flavourFontSize: 15.0,
    flavourItalic: true,
    searchFontSize: 18.0,
    noticeFontSize: 15.0,
    homeLabelFontSize: 14.0,
    homeLabelFontWeight: FontWeight.w500,
    counterFontSize: 13.0,
    counterTabularFigures: true,
    entryTitleFontSize: 40.0,
    entryTitleFontWeight: FontWeight.w700,
    entryHeadwordFontWeight: FontWeight.w700,
    entryBodyFontSize: 18.0,
    entryStrongFontWeight: FontWeight.w600, // bold words in sections
    sectionHeadingFontSize: 20.0, // With The Works headings
    sectionHeadingFontWeight: FontWeight.w600,
  ),

  // Spacing, in logical pixels.
  spacing: SpacingTokens(
    screenHorizontal: 32.0,
    canopyTop: 16.0,
    canopyLinkGap: 4.0, // plus buttonPaddingH on each side = 28 between labels
    canopyFlavourGap: 4.0,
    titleTaglineGap: 0.0,
    headerToSearchGapLines: 2.0, // 2 body lines = 54 px
    searchToNoticeGap: 16.0,
    searchInnerHorizontal: 20.0,
    searchIconGap: 12.0,
    groundHorizontal: 24.0,
    groundBottom: 12.0,
    homeIconLabelGap: 6.0,
    entryTop: 48.0, // above the entry title
    entryTitleGap: 4.0, // title to part-of-speech line
    entryBlockGap: 28.0, // between the entry's blocks
    familyBoxPadding: 16.0,
    suggestionGap: 4.0, // between suggested words
    buttonPaddingH: 12.0, // inside text buttons, left and right
    paragraphGap: 10.0, // between paragraphs and list items
    listIndent: 22.0, // per list level, bullet included
    sectionHeadingGap: 8.0, // section heading to its text
    chipGap: 8.0, // between words in link rows and the trail
  ),

  // Component sizes, in logical pixels.
  sizes: SizeTokens(
    searchMaxWidth: 584.0,
    searchHeight: 52.0,
    searchCornerRadius: 26.0,
    searchBorderWidth: 1.0,
    searchFocusedBorderWidth: 1.5,
    searchIconSize: 20.0,
    minTapTarget: 44.0,
    homeIconSize: 20.0,
    exitIconSize: 32.0,
    accordionIconSize: 24.0, // chevron on Morse / Translations
    recentMenuShiftX: 24.0, // Recent Words menu opens right of the button
    recentMenuLift: 8.0, // and this far above it
    recentItemHeight: 36.0, // half the gap of the 48 pt menu default
    groundHeight: 56.0,
    familyBoxBorderWidth: 1.0,
    familyBoxCornerRadius: 12.0,
    extrasCardEdgeWidth: 4.0, // his Extras portal cards (IMG_2249)
    predictionRowHeight: 40.0,
    predictionsMaxHeight: 420.0,
    swatchWidth: 128.0, // fits rgb(255, 255, 255) under the block
    swatchHeight: 64.0,
  ),

  // J. Layout and orientation.
  layout: LayoutTokens(
    contentMaxWidth: 760.0,
    searchWidthFraction: 0.8,
    titleMaxWidthFraction: 0.96,
    centerStageBiasPortrait: -0.25,
    centerStageBiasLandscape: -0.15,
    homeAnchorAlignment: HomeAnchorAlignment.center,
    flavourMaxLines: 2,
    maxTextScale: 1.3,
    reserveNoticeSpace: true,
    suggestionLimit: 5,
    imageCount: 5,
    imageTitleMaxLines: 2,
    recentWordsMax: 10,
    predictiveFrom: 4,
    predictiveCount: 21, // 5 before + the closest + 15 after (client, 27 Dec)
    predictiveBefore: 5,
    predictiveMeanings: 12,
    predictiveTitleMinHeight: 640.0,
  ),

  // Motion, in milliseconds.
  motion: MotionTokens(
    noticeFadeMs: 180,
    focusBorderMs: 150,
    pageTransitionMs: 300,
    linkNoticeMs: 2500, // 'No entry for …' notice
  ),

  // Every user-visible string.
  copy: CopyStrings(
    appTitle: 'Lexomasticon',
    title: 'Lexomasticon', // rendered uppercase + tracked
    titleSemanticsLabel: 'Lexomasticon',
    tagline: 'A word engine like no other',
    // PLACEHOLDER labels, awaiting the client's own.
    canopyLinks: <CanopyLinkSpec>[
      CanopyLinkSpec(id: 'link1', label: 'Link 1'),
      CanopyLinkSpec(id: 'link2', label: 'Link 2'),
      CanopyLinkSpec(id: 'link3', label: 'Link 3'),
    ],
    flavourText: '[Flavour text placeholder]', // PLACEHOLDER copy
    searchHint: '', // empty bubble
    searchSemanticsLabel: 'Search Lexomasticon',
    searchNotFound: 'No entry for "{query}" yet.',
    searchLibraryUnavailable: "The library couldn't be loaded.",
    entryPartOfSpeechFormat: '{word} ({pos})',
    entryDefinitionLabel: '', // empty = the definition starts with the word
    entryHeadwordSeparator: ' — ',
    // Drought Flag: shown under the Editorial Flag badge.
    entryDefinitionMissing:
        'Unmapped rare word: definition awaiting editorial input.',
    entryRelatedLabel: 'Related Entries:',
    entryRelatedSeparator: ' • ',
    entryWorksButton: 'View With The Works',
    entryWorksReturn: 'Return to The Surface',
    entryImagesButton: 'See Images',
    entryImagesHide: 'Hide Images',
    imagesNeedKey: "Images aren't available in this version of the app.",
    imagesFailed:
        "Images couldn't load. Check the internet connection and try again.",
    imagesNone: 'No images found for this word.',
    imagesOpenSource: 'Open source page',
    imagesClose: 'Close',
    imagesOpenFailed: "Couldn't open the page.",
    entryListBullet: '•',
    entryLabelSeparator: ': ',
    entryLinkMissingFormat: '{word}, no entry yet',
    linkUnavailableNotice: 'No entry for “{word}” yet.',
    editorialFlagLabel: 'Editorial Flag',
    sectionAwaitingEditorial: 'Awaiting editorial input.',
    trailArrow: '→',
    accordionSemanticsHint: 'Double-tap to open or close',
    levelElementary: 'Elementary',
    levelStandard: 'Standard',
    levelAdvanced: 'Advanced',
    levelLexomasticon: 'Lexomasticon',
    homeLabel: 'Home',
    homeSemanticsLabel: 'Return home',
    exitSemanticsLabel: 'Close and return home',
    navBackSemanticsLabel: 'Previous word',
    navForwardSemanticsLabel: 'Next word',
    recentWordsLabel: 'Recent History',
    recentWordsEmpty: 'No recent history yet',
    entryCounterFormatOne: '{count} entry',
    entryCounterFormatMany: '{count} entries',
    entryCounterPlaceholder: '— entries', // until the library has loaded
    entryCounterSemanticsFormat: '{count} entries in the library',
    entryCounterSemanticsFormatOne: '{count} entry in the library',
    entryCounterSemanticsPlaceholder: 'Entry count not available yet',
  ),

  // ON/OFF switches. Home has no switch: it is always shown.
  toggles: FeatureToggles(
    showFlavourText: false, // off until the client supplies the text
    showCanopyLinks: false, // off until the client supplies the links
    showSearchIcon: true,
    showHomeLabel: true,
    showEntryCounter: true,
  ),

  // Icons (code-only, not JSON-overridable).
  searchIcon: Icons.search,
  homeIcon: Icons.home_outlined,
  exitIcon: Icons.close,
  recentWordsIcon: Icons.history,
  backIcon: Icons.chevron_left, // the < of the < X > bar
  forwardIcon: Icons.chevron_right, // the >
  expandIcon: Icons.expand_more, // folded Morse / Translations
  collapseIcon: Icons.expand_less, // and once open
);
