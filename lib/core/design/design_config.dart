import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:lexomasticon/core/design/json_readers.dart';
import 'package:lexomasticon/core/design/tokens_copy.dart';
import 'package:lexomasticon/core/design/tokens_metrics.dart';
import 'package:lexomasticon/core/design/tokens_visual.dart';

/// The single accent switch. JSON: `"crimson"` or `"purple"`.
enum AccentChoice { crimson, purple }

/// The root of the central design configuration.
///
/// An immutable value object: defaults live in `design_defaults.dart`, a
/// partial JSON override is applied with [DesignConfig.fromJson] (the bundled
/// file, then the Design Panel's saved edits via `DesignConfigCubit.edit`). Identity equality is intentional (no
/// Equatable): the config is always replaced wholesale.
@immutable
class DesignConfig {
  const DesignConfig({
    required this.colors,
    required this.accent,
    required this.typography,
    required this.spacing,
    required this.sizes,
    required this.layout,
    required this.motion,
    required this.copy,
    required this.toggles,
    required this.searchIcon,
    required this.homeIcon,
    required this.exitIcon,
    required this.recentWordsIcon,
    required this.backIcon,
    required this.forwardIcon,
    required this.expandIcon,
    required this.collapseIcon,
  });

  /// Applies a partial override on top of [fallback]. Missing or invalid
  /// keys keep the fallback value. Icons are code-only and always come from
  /// [fallback].
  factory DesignConfig.fromJson(
    Map<String, Object?> json, {
    required DesignConfig fallback,
  }) {
    return DesignConfig(
      colors: ColorTokens.fromJson(
        readGroup(json, 'colors'),
        fallback: fallback.colors,
      ),
      accent: readEnum(json, 'accent', AccentChoice.values, fallback.accent),
      typography: TypographyTokens.fromJson(
        readGroup(json, 'typography'),
        fallback: fallback.typography,
      ),
      spacing: SpacingTokens.fromJson(
        readGroup(json, 'spacing'),
        fallback: fallback.spacing,
      ),
      sizes: SizeTokens.fromJson(
        readGroup(json, 'sizes'),
        fallback: fallback.sizes,
      ),
      layout: LayoutTokens.fromJson(
        readGroup(json, 'layout'),
        fallback: fallback.layout,
      ),
      motion: MotionTokens.fromJson(
        readGroup(json, 'motion'),
        fallback: fallback.motion,
      ),
      copy: CopyStrings.fromJson(
        readGroup(json, 'copy'),
        fallback: fallback.copy,
      ),
      toggles: FeatureToggles.fromJson(
        readGroup(json, 'toggles'),
        fallback: fallback.toggles,
      ),
      searchIcon: fallback.searchIcon,
      homeIcon: fallback.homeIcon,
      exitIcon: fallback.exitIcon,
      recentWordsIcon: fallback.recentWordsIcon,
      backIcon: fallback.backIcon,
      forwardIcon: fallback.forwardIcon,
      expandIcon: fallback.expandIcon,
      collapseIcon: fallback.collapseIcon,
    );
  }

  final ColorTokens colors;
  final AccentChoice accent;
  final TypographyTokens typography;
  final SpacingTokens spacing;
  final SizeTokens sizes;
  final LayoutTokens layout;
  final MotionTokens motion;
  final CopyStrings copy;
  final FeatureToggles toggles;
  final IconData searchIcon;
  final IconData homeIcon;

  /// The X that closes any page above home.
  final IconData exitIcon;
  final IconData recentWordsIcon;

  /// The `<` and `>` of the entry page's `< X >` bar.
  final IconData backIcon;
  final IconData forwardIcon;

  /// The one accent colour. Consumers: tagline, focused search border,
  /// cursor and text selection. Nothing else.
  Color get accentColor => switch (accent) {
    AccentChoice.crimson => colors.accentCrimson,
    AccentChoice.purple => colors.accentPurple,
  };

  /// The "double space" between the header block and the search bubble:
  /// lines x body font size x body line height (54 at defaults).
  double get headerToSearchGap =>
      spacing.headerToSearchGapLines *
      typography.bodyFontSize *
      typography.bodyLineHeight;

  /// Title letter spacing in pixels (52 x 0.45 = 23.4 at defaults).
  double get titleTrackingPx =>
      typography.titleFontSize * typography.titleTrackingEm;

  /// After a miss with the drop-down open: the message and its words get at
  /// most half of the page under the bubble (they scroll), the list the rest.
  double missedNoticeMaxHeight(double pageHeight) =>
      math.max(0, (pageHeight - sizes.searchHeight) / 2);

  /// Minimum height reserved for the search notice (one body-height line).
  double get noticeReservedHeight =>
      typography.noticeFontSize * typography.bodyLineHeight;

  /// stageWidth = min(contentMaxWidth, viewportWidth - 2 x screenHorizontal).
  double stageWidthFor(double viewportWidth) {
    final double available = viewportWidth - 2 * spacing.screenHorizontal;
    return math.max(0.0, math.min(layout.contentMaxWidth, available));
  }

  /// bubbleWidth = min(searchMaxWidth, searchWidthFraction x stageWidth).
  double bubbleWidthFor(double stageWidth) =>
      math.min(sizes.searchMaxWidth, layout.searchWidthFraction * stageWidth);

  /// titleBoxWidth = titleMaxWidthFraction x stageWidth.
  double titleBoxWidthFor(double stageWidth) =>
      layout.titleMaxWidthFraction * stageWidth;

  /// Vertical alignment of the centre block for the current orientation.
  double centerStageBias({required bool isLandscape}) => isLandscape
      ? layout.centerStageBiasLandscape
      : layout.centerStageBiasPortrait;

  final IconData expandIcon;

  final IconData collapseIcon;

  DesignConfig copyWith({
    ColorTokens? colors,
    AccentChoice? accent,
    TypographyTokens? typography,
    SpacingTokens? spacing,
    SizeTokens? sizes,
    LayoutTokens? layout,
    MotionTokens? motion,
    CopyStrings? copy,
    FeatureToggles? toggles,
    IconData? searchIcon,
    IconData? homeIcon,
    IconData? exitIcon,
    IconData? recentWordsIcon,
    IconData? backIcon,
    IconData? forwardIcon,
    IconData? expandIcon,
    IconData? collapseIcon,
  }) {
    return DesignConfig(
      colors: colors ?? this.colors,
      accent: accent ?? this.accent,
      typography: typography ?? this.typography,
      spacing: spacing ?? this.spacing,
      sizes: sizes ?? this.sizes,
      layout: layout ?? this.layout,
      motion: motion ?? this.motion,
      copy: copy ?? this.copy,
      toggles: toggles ?? this.toggles,
      searchIcon: searchIcon ?? this.searchIcon,
      homeIcon: homeIcon ?? this.homeIcon,
      exitIcon: exitIcon ?? this.exitIcon,
      recentWordsIcon: recentWordsIcon ?? this.recentWordsIcon,
      backIcon: backIcon ?? this.backIcon,
      forwardIcon: forwardIcon ?? this.forwardIcon,
      expandIcon: expandIcon ?? this.expandIcon,
      collapseIcon: collapseIcon ?? this.collapseIcon,
    );
  }
}
