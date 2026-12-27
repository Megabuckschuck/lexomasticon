// What the hidden Design Panel shows: every control, its label, the setting
// it writes (the same `group.name` path as design_overrides.json) and its
// range. Add a row here to expose another setting; the panel needs no change.

import 'package:flutter/painting.dart';

import 'package:lexomasticon/core/design/design_config.dart';
import 'package:lexomasticon/core/design/design_defaults.dart';
import 'package:lexomasticon/core/design/tokens_metrics.dart';
import 'package:lexomasticon/core/design/tokens_poetry.dart';

sealed class PanelControl {
  const PanelControl(this.label, this.path);

  final String label;

  /// JSON override path, e.g. `['typography', 'titleFontSize']`.
  final List<String> path;
}

class PanelSlider extends PanelControl {
  const PanelSlider(
    super.label,
    super.path, {
    required this.min,
    required this.max,
    required this.read,
    this.whole = false,
    double? step,
  }) : _step = step;

  final double min;
  final double max;

  /// Whole numbers only (weights, line counts); written as an int.
  final bool whole;
  final double Function(DesignConfig config) read;
  final double? _step;

  /// About 100 steps across the range, or 1 for whole-number sliders.
  double get step {
    final double span = max - min;
    return _step ??
        (whole
            ? 1
            : span <= 2.5
            ? 0.01
            : span <= 25
            ? 0.1
            : 1);
  }

  int get divisions => ((max - min) / step).round();

  /// The JSON value written for slider position [value], snapped to [step].
  num encode(double value) {
    final double snapped = min + ((value - min) / step).round() * step;
    return whole
        ? snapped.round()
        : double.parse(snapped.toStringAsFixed(_decimals));
  }

  String format(double value) =>
      whole ? value.round().toString() : value.toStringAsFixed(_decimals);

  int get _decimals => step < 0.1
      ? 2
      : step < 1
      ? 1
      : 0;
}

class PanelSwitch extends PanelControl {
  const PanelSwitch(super.label, super.path, {required this.read});

  final bool Function(DesignConfig config) read;
}

class PanelText extends PanelControl {
  const PanelText(super.label, super.path, {required this.read, this.encode});

  final String Function(DesignConfig config) read;

  /// Builds the JSON value from the typed text (default: the text itself).
  final Object? Function(DesignConfig config, String text)? encode;
}

/// A `#RRGGBB` field; only complete, valid codes are written.
class PanelColor extends PanelControl {
  const PanelColor(super.label, super.path, {required this.read});

  final Color Function(DesignConfig config) read;

  static String hex(Color color) =>
      '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

class PanelChoice extends PanelControl {
  const PanelChoice(
    super.label,
    super.path, {
    required this.options,
    required this.read,
  });

  final List<String> options;
  final String Function(DesignConfig config) read;
}

class PanelSection {
  const PanelSection(this.title, this.controls);

  final String title;
  final List<PanelControl> controls;
}

/// The panel's own wording and spacing (it is a tool, not part of the
/// canvas, so it does not follow the canvas tokens).
abstract final class DesignPanelChrome {
  static const String title = 'Design Panel';
  static const String note =
      'Changes show instantly and are saved on this iPad.';
  static const String reset = 'Reset all changes';
  static const String done = 'Done';
  static const String hexHint = '#RRGGBB';
  static const String library = 'Words';
  static const String addWords = 'Add words from Files…';
  static const String addWordsBusy = 'Adding words…';
  static const String reportTitle = 'Words added';
  static const String reportFailed =
      "The words couldn't be saved. Nothing was changed. Please try again.";
  static String reportSummary(int added, int updated, int unchanged, int bad) =>
      '$added added · $updated updated · $unchanged unchanged · $bad not read';
  static String reportLine(String word, String what) => '$word: $what';
  static const String outcomeAdded = 'added';
  static const String outcomeUpdated = 'updated';
  static const String outcomeUnchanged = 'already up to date';
  static const String problemUnreadable = "couldn't be read as text";
  static const String problemNotMarkdown = 'not a .md file';
  static const String problemNotAnEntry =
      'no front matter and no definition, so not a word entry';
  static const double heightFraction = 0.55;
  static const double padding = 24;
  static const double rowGap = 8;
  static const double sectionGap = 20;
  static const double valueWidth = 56;
  static const double swatchSize = 24;

  /// Slider width relative to its label.
  static const int sliderFlex = 2;
}

PanelSlider _size(
  String label,
  String group,
  String key,
  double min,
  double max,
  double Function(DesignConfig c) read,
) => PanelSlider(label, <String>[group, key], min: min, max: max, read: read);

PanelSlider _weight(
  String label,
  String key,
  FontWeight Function(DesignConfig c) read,
) => PanelSlider(
  label,
  <String>['typography', key],
  min: 100,
  max: 900,
  whole: true,
  read: (DesignConfig c) => read(c).value.toDouble(),
);

PanelColor _color(
  String label,
  String key,
  Color Function(DesignConfig c) read,
) => PanelColor(label, <String>['colors', key], read: read);

PanelSwitch _toggle(
  String label,
  String group,
  String key,
  bool Function(DesignConfig c) read,
) => PanelSwitch(label, <String>[group, key], read: read);

PanelText _copy(
  String label,
  String key,
  String Function(DesignConfig c) read,
) => PanelText(label, <String>['copy', key], read: read);

PanelText _poetry(
  String label,
  String key,
  String Function(PoetryCopy p) read,
) => PanelText(label, <String>[
  'copy',
  'poetry',
  key,
], read: (c) => read(c.copy.poetry));

PanelText _linkLabel(int index) => PanelText(
  'Top link ${index + 1}',
  const <String>['copy', 'canopyLinks'],
  read: (DesignConfig c) => c.copy.canopyLinks[index].label,
  encode: (DesignConfig c, String text) => <Map<String, String>>[
    for (final (int i, link) in c.copy.canopyLinks.indexed)
      <String, String>{'id': link.id, 'label': i == index ? text : link.label},
  ],
);

final List<PanelSection> kDesignPanelSections = <PanelSection>[
  PanelSection('Accent and colours', <PanelControl>[
    PanelChoice(
      'Accent',
      const <String>['accent'],
      options: <String>[for (final a in AccentChoice.values) a.name],
      read: (c) => c.accent.name,
    ),
    _color('Background', 'background', (c) => c.colors.background),
    _color('Search bubble fill', 'surface', (c) => c.colors.surface),
    _color('Search bubble outline', 'border', (c) => c.colors.border),
    _color('Title and typed text', 'textPrimary', (c) => c.colors.textPrimary),
    _color('Links and Home', 'textSecondary', (c) => c.colors.textSecondary),
    _color('Flavour text and counter', 'textMuted', (c) => c.colors.textMuted),
    _color('Crimson accent', 'accentCrimson', (c) => c.colors.accentCrimson),
    _color('Purple accent', 'accentPurple', (c) => c.colors.accentPurple),
    _color(
      'Entry word (crimson, opens the definition)',
      'entryHeadword',
      (c) => c.colors.entryHeadword,
    ),
    _color(
      'Recent Words menu outline',
      'menuBorder',
      (c) => c.colors.menuBorder,
    ),
    _color(
      'Related Entries box outline',
      'familyBoxBorder',
      (c) => c.colors.familyBoxBorder,
    ),
    _color('Links to other words', 'entryLink', (c) => c.colors.entryLink),
    _color('Greyed-out < and >', 'navDisabled', (c) => c.colors.navDisabled),
  ]),
  PanelSection('Show or hide', <PanelControl>[
    _toggle(
      'Flavour text',
      'toggles',
      'showFlavourText',
      (c) => c.toggles.showFlavourText,
    ),
    _toggle(
      'Top links',
      'toggles',
      'showCanopyLinks',
      (c) => c.toggles.showCanopyLinks,
    ),
    _toggle(
      'Search icon',
      'toggles',
      'showSearchIcon',
      (c) => c.toggles.showSearchIcon,
    ),
    _toggle(
      'Word "Home"',
      'toggles',
      'showHomeLabel',
      (c) => c.toggles.showHomeLabel,
    ),
    _toggle(
      'Entry counter',
      'toggles',
      'showEntryCounter',
      (c) => c.toggles.showEntryCounter,
    ),
    _toggle(
      'Title in capitals',
      'typography',
      'titleUppercase',
      (c) => c.typography.titleUppercase,
    ),
    _toggle(
      'Tagline in italics',
      'typography',
      'taglineItalic',
      (c) => c.typography.taglineItalic,
    ),
    _toggle(
      'Flavour text in italics',
      'typography',
      'flavourItalic',
      (c) => c.typography.flavourItalic,
    ),
  ]),
  PanelSection('Wording', <PanelControl>[
    _copy('Title', 'title', (c) => c.copy.title),
    _copy('Tagline', 'tagline', (c) => c.copy.tagline),
    _copy('Flavour text', 'flavourText', (c) => c.copy.flavourText),
    for (int i = 0; i < kDefaultDesignConfig.copy.canopyLinks.length; i++)
      _linkLabel(i),
    _copy('Search hint', 'searchHint', (c) => c.copy.searchHint),
    _copy('Home label', 'homeLabel', (c) => c.copy.homeLabel),
    _copy('No entry found', 'searchNotFound', (c) => c.copy.searchNotFound),
    _copy(
      'Definition label',
      'entryDefinitionLabel',
      (c) => c.copy.entryDefinitionLabel,
    ),
    _copy(
      'After the crimson word',
      'entryHeadwordSeparator',
      (c) => c.copy.entryHeadwordSeparator,
    ),
    _copy(
      'Related Entries label',
      'entryRelatedLabel',
      (c) => c.copy.entryRelatedLabel,
    ),
    _copy(
      'With The Works button',
      'entryWorksButton',
      (c) => c.copy.entryWorksButton,
    ),
    _copy(
      'With The Works button, once open',
      'entryWorksReturn',
      (c) => c.copy.entryWorksReturn,
    ),
    _copy(
      'See Images button',
      'entryImagesButton',
      (c) => c.copy.entryImagesButton,
    ),
    _copy(
      'See Images button, once open',
      'entryImagesHide',
      (c) => c.copy.entryImagesHide,
    ),
    _copy(
      'Link with no entry, when tapped',
      'linkUnavailableNotice',
      (c) => c.copy.linkUnavailableNotice,
    ),
    _copy(
      'Editorial Flag badge',
      'editorialFlagLabel',
      (c) => c.copy.editorialFlagLabel,
    ),
    _copy(
      'No definition (under the flag)',
      'entryDefinitionMissing',
      (c) => c.copy.entryDefinitionMissing,
    ),
    _copy(
      'Empty section (under the flag)',
      'sectionAwaitingEditorial',
      (c) => c.copy.sectionAwaitingEditorial,
    ),
    _copy(
      'Definition level 1',
      'levelElementary',
      (c) => c.copy.levelElementary,
    ),
    _copy('Definition level 2', 'levelStandard', (c) => c.copy.levelStandard),
    _copy('Definition level 3', 'levelAdvanced', (c) => c.copy.levelAdvanced),
    _copy(
      'Definition level 4',
      'levelLexomasticon',
      (c) => c.copy.levelLexomasticon,
    ),
    _copy(
      'Counter, one entry',
      'entryCounterFormatOne',
      (c) => c.copy.entryCounterFormatOne,
    ),
    _copy(
      'Counter, many entries',
      'entryCounterFormatMany',
      (c) => c.copy.entryCounterFormatMany,
    ),
    _poetry('Poetry Corner name', 'buttonLabel', (p) => p.buttonLabel),
    PanelText('Extras name', const <String>[
      'copy',
      'extrasButton',
    ], read: (DesignConfig c) => c.copy.extrasButton),
    PanelText('Colour Search name', const <String>[
      'copy',
      'colour',
      'buttonLabel',
    ], read: (DesignConfig c) => c.copy.colour.buttonLabel),
    PanelText('Search drop-down: closest', const <String>[
      'copy',
      'closestWords',
    ], read: (DesignConfig c) => c.copy.closestWords),
    PanelText('Search drop-down: meaning', const <String>[
      'copy',
      'meaningMatches',
    ], read: (DesignConfig c) => c.copy.meaningMatches),
    _poetry('Poetry Corner line', 'header', (p) => p.header),
    _poetry('Poetry: seed word', 'seedLabel', (p) => p.seedLabel),
    _poetry('Poetry: scene', 'sceneLabel', (p) => p.sceneLabel),
    _poetry('Poetry: theme', 'themeLabel', (p) => p.themeLabel),
    _poetry('Poetry: meaning', 'meaningLabel', (p) => p.meaningLabel),
    _poetry('Poetry: style', 'styleLabel', (p) => p.styleLabel),
    _poetry(
      'Poetry: custom style',
      'customStyleLabel',
      (p) => p.customStyleLabel,
    ),
    _poetry('Poetry: tone', 'toneLabel', (p) => p.toneLabel),
    _poetry('Poetry: Write button', 'writeButton', (p) => p.writeButton),
    _poetry('Poetry: writing', 'writing', (p) => p.writing),
    _poetry('Poetry: write failed', 'writeFailed', (p) => p.writeFailed),
    _poetry('Poetry: style failed', 'styleFailed', (p) => p.styleFailed),
    _poetry('Poetry: shape box', 'shapeTitle', (p) => p.shapeTitle),
    _poetry('Poetry: mood box', 'noteTitle', (p) => p.noteTitle),
  ]),
  PanelSection('Text', <PanelControl>[
    _size(
      'Entry title size',
      'typography',
      'entryTitleFontSize',
      20,
      80,
      (c) => c.typography.entryTitleFontSize,
    ),
    _weight(
      'Entry word weight',
      'entryHeadwordFontWeight',
      (c) => c.typography.entryHeadwordFontWeight,
    ),
    _size(
      'Entry definition size',
      'typography',
      'entryBodyFontSize',
      12,
      32,
      (c) => c.typography.entryBodyFontSize,
    ),
    _size(
      'Title size',
      'typography',
      'titleFontSize',
      24,
      96,
      (c) => c.typography.titleFontSize,
    ),
    _weight(
      'Title weight',
      'titleFontWeight',
      (c) => c.typography.titleFontWeight,
    ),
    _size(
      'Title letter spacing (em)',
      'typography',
      'titleTrackingEm',
      0,
      1,
      (c) => c.typography.titleTrackingEm,
    ),
    _size(
      'Tagline size',
      'typography',
      'taglineFontSize',
      6,
      48,
      (c) => c.typography.taglineFontSize,
    ),
    _weight(
      'Tagline weight',
      'taglineFontWeight',
      (c) => c.typography.taglineFontWeight,
    ),
    _size(
      'Tagline letter spacing (em)',
      'typography',
      'taglineTrackingEm',
      0,
      1,
      (c) => c.typography.taglineTrackingEm,
    ),
    _size(
      'Body size',
      'typography',
      'bodyFontSize',
      12,
      32,
      (c) => c.typography.bodyFontSize,
    ),
    _size(
      'Line spacing',
      'typography',
      'bodyLineHeight',
      1,
      2.5,
      (c) => c.typography.bodyLineHeight,
    ),
    _size(
      'Top link size',
      'typography',
      'canopyLinkFontSize',
      10,
      28,
      (c) => c.typography.canopyLinkFontSize,
    ),
    _weight(
      'Top link weight',
      'canopyLinkFontWeight',
      (c) => c.typography.canopyLinkFontWeight,
    ),
    _size(
      'Flavour text size',
      'typography',
      'flavourFontSize',
      10,
      28,
      (c) => c.typography.flavourFontSize,
    ),
    _size(
      'Search text size',
      'typography',
      'searchFontSize',
      12,
      32,
      (c) => c.typography.searchFontSize,
    ),
    _size(
      'Home label size',
      'typography',
      'homeLabelFontSize',
      10,
      24,
      (c) => c.typography.homeLabelFontSize,
    ),
    _size(
      'Counter size',
      'typography',
      'counterFontSize',
      10,
      24,
      (c) => c.typography.counterFontSize,
    ),
  ]),
  PanelSection('Spacing', <PanelControl>[
    _size(
      'Title to tagline gap',
      'spacing',
      'titleTaglineGap',
      0,
      40,
      (c) => c.spacing.titleTaglineGap,
    ),
    _size(
      'Header to search gap (lines)',
      'spacing',
      'headerToSearchGapLines',
      0,
      6,
      (c) => c.spacing.headerToSearchGapLines,
    ),
    _size(
      'Top margin',
      'spacing',
      'canopyTop',
      0,
      80,
      (c) => c.spacing.canopyTop,
    ),
    _size(
      'Gap between top links',
      'spacing',
      'canopyLinkGap',
      0,
      80,
      (c) => c.spacing.canopyLinkGap,
    ),
    _size(
      'Button inner padding',
      'spacing',
      'buttonPaddingH',
      0,
      40,
      (c) => c.spacing.buttonPaddingH,
    ),
    _size(
      'Links to flavour text gap',
      'spacing',
      'canopyFlavourGap',
      0,
      40,
      (c) => c.spacing.canopyFlavourGap,
    ),
    _size(
      'Side margins',
      'spacing',
      'screenHorizontal',
      0,
      120,
      (c) => c.spacing.screenHorizontal,
    ),
    _size(
      'Bottom margin',
      'spacing',
      'groundBottom',
      0,
      60,
      (c) => c.spacing.groundBottom,
    ),
  ]),
  PanelSection('Search bubble and layout', <PanelControl>[
    _size(
      'Bubble max width',
      'sizes',
      'searchMaxWidth',
      240,
      900,
      (c) => c.sizes.searchMaxWidth,
    ),
    _size(
      'Bubble width (share of page)',
      'layout',
      'searchWidthFraction',
      0.3,
      1,
      (c) => c.layout.searchWidthFraction,
    ),
    _size(
      'Bubble height',
      'sizes',
      'searchHeight',
      36,
      96,
      (c) => c.sizes.searchHeight,
    ),
    _size(
      'Bubble corner radius',
      'sizes',
      'searchCornerRadius',
      0,
      48,
      (c) => c.sizes.searchCornerRadius,
    ),
    _size(
      'Exit (X) icon size',
      'sizes',
      'exitIconSize',
      16,
      56,
      (c) => c.sizes.exitIconSize,
    ),
    _size(
      'Recent Words menu: shift right',
      'sizes',
      'recentMenuShiftX',
      0,
      120,
      (c) => c.sizes.recentMenuShiftX,
    ),
    _size(
      'Recent Words menu: gap above the button',
      'sizes',
      'recentMenuLift',
      0,
      60,
      (c) => c.sizes.recentMenuLift,
    ),
    _size(
      'Recent History: word row height',
      'sizes',
      'recentItemHeight',
      24,
      64,
      (c) => c.sizes.recentItemHeight,
    ),
    _size(
      'Home icon size',
      'sizes',
      'homeIconSize',
      12,
      40,
      (c) => c.sizes.homeIconSize,
    ),
    _size(
      'Extras cards: coloured edge thickness',
      'sizes',
      'extrasCardEdgeWidth',
      0,
      12,
      (c) => c.sizes.extrasCardEdgeWidth,
    ),
    _size(
      'Title height, portrait (-1 top, 1 bottom)',
      'layout',
      'centerStageBiasPortrait',
      -1,
      1,
      (c) => c.layout.centerStageBiasPortrait,
    ),
    _size(
      'Title height, landscape',
      'layout',
      'centerStageBiasLandscape',
      -1,
      1,
      (c) => c.layout.centerStageBiasLandscape,
    ),
    PanelSlider(
      'Flavour text max lines',
      const <String>['layout', 'flavourMaxLines'],
      min: 1,
      max: 4,
      whole: true,
      read: (c) => c.layout.flavourMaxLines.toDouble(),
    ),
    PanelSlider(
      'See Images: number of pictures',
      const <String>['layout', 'imageCount'],
      min: 1,
      max: 10,
      whole: true,
      read: (c) => c.layout.imageCount.toDouble(),
    ),
    PanelSlider(
      'See Images: title lines',
      const <String>['layout', 'imageTitleMaxLines'],
      min: 1,
      max: 4,
      whole: true,
      read: (c) => c.layout.imageTitleMaxLines.toDouble(),
    ),
    PanelSlider(
      'Recent History: number of words',
      const <String>['layout', 'recentWordsMax'],
      min: 5,
      max: 30,
      whole: true,
      read: (c) => c.layout.recentWordsMax.toDouble(),
    ),
    PanelSlider(
      'Search drop-down: letters before it opens',
      const <String>['layout', 'predictiveFrom'],
      min: 2,
      max: 6,
      whole: true,
      read: (c) => c.layout.predictiveFrom.toDouble(),
    ),
    PanelSlider(
      'Search drop-down: number of words',
      const <String>['layout', 'predictiveCount'],
      min: 5,
      max: 40,
      whole: true,
      read: (c) => c.layout.predictiveCount.toDouble(),
    ),
    PanelSlider(
      'Search drop-down: words before the closest',
      const <String>['layout', 'predictiveBefore'],
      min: 0,
      max: 20,
      whole: true,
      read: (c) => c.layout.predictiveBefore.toDouble(),
    ),
    PanelSlider(
      'Search drop-down: words found by meaning',
      const <String>['layout', 'predictiveMeanings'],
      min: 0,
      max: 40,
      whole: true,
      read: (c) => c.layout.predictiveMeanings.toDouble(),
    ),
    _size(
      'Search drop-down: row height',
      'sizes',
      'predictionRowHeight',
      28,
      64,
      (c) => c.sizes.predictionRowHeight,
    ),
    _size(
      'Search drop-down: greatest height',
      'sizes',
      'predictionsMaxHeight',
      160,
      800,
      (c) => c.sizes.predictionsMaxHeight,
    ),
    _size(
      'Colour Search: swatch width',
      'sizes',
      'swatchWidth',
      96,
      200,
      (c) => c.sizes.swatchWidth,
    ),
    _size(
      'Colour Search: swatch height',
      'sizes',
      'swatchHeight',
      32,
      160,
      (c) => c.sizes.swatchHeight,
    ),
    PanelChoice(
      'Home position',
      const <String>['layout', 'homeAnchorAlignment'],
      options: <String>[for (final a in HomeAnchorAlignment.values) a.name],
      read: (c) => c.layout.homeAnchorAlignment.name,
    ),
  ]),
];
