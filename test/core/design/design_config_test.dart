import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/core/design/design_config.dart';
import 'package:lexomasticon/core/design/design_defaults.dart';
import 'package:lexomasticon/core/design/json_readers.dart';
import 'package:lexomasticon/core/design/tokens_metrics.dart';

void main() {
  const defaults = kDefaultDesignConfig;

  group('fromJson partial override', () {
    test('copy.poetry: a partial override changes only the named strings', () {
      final config = DesignConfig.fromJson(const <String, Object?>{
        'copy': <String, Object?>{
          'poetry': <String, Object?>{'buttonLabel': 'Poem Nook'},
        },
      }, fallback: defaults);
      expect(config.copy.poetry.buttonLabel, 'Poem Nook');
      expect(config.copy.poetry.header, defaults.copy.poetry.header);
      expect(config.copy.title, defaults.copy.title);
      // Layered again (Design Panel edits re-apply over the current config).
      final again = DesignConfig.fromJson(const <String, Object?>{
        'copy': <String, Object?>{'title': 'X'},
      }, fallback: config);
      expect(again.copy.poetry.buttonLabel, 'Poem Nook');
    });

    test('copy.poetry: wrong types and a non-map group fall back', () {
      final bad = DesignConfig.fromJson(const <String, Object?>{
        'copy': <String, Object?>{
          'poetry': <String, Object?>{'buttonLabel': 42, 'writeButton': null},
        },
      }, fallback: defaults);
      expect(bad.copy.poetry.buttonLabel, defaults.copy.poetry.buttonLabel);
      expect(bad.copy.poetry.writeButton, defaults.copy.poetry.writeButton);
      final notMap = DesignConfig.fromJson(const <String, Object?>{
        'copy': <String, Object?>{'poetry': 'nonsense'},
      }, fallback: defaults);
      expect(notMap.copy.poetry.header, defaults.copy.poetry.header);
    });

    test('changes only the named typography key', () {
      final config = DesignConfig.fromJson(const <String, Object?>{
        'typography': <String, Object?>{'taglineFontSize': 28},
      }, fallback: defaults);

      expect(config.typography.taglineFontSize, 28.0);
      expect(
        config.typography.titleFontSize,
        defaults.typography.titleFontSize,
      );
      expect(
        config.typography.bodyLineHeight,
        defaults.typography.bodyLineHeight,
      );
      expect(config.accent, defaults.accent);
      expect(config.colors.background, defaults.colors.background);
      expect(config.copy.title, defaults.copy.title);
    });

    test('changes only the accent', () {
      final config = DesignConfig.fromJson(const <String, Object?>{
        'accent': 'purple',
      }, fallback: defaults);

      expect(config.accent, AccentChoice.purple);
      expect(
        config.typography.taglineFontSize,
        defaults.typography.taglineFontSize,
      );
      expect(config.colors.accentCrimson, defaults.colors.accentCrimson);
      expect(config.searchIcon, defaults.searchIcon);
      expect(config.homeIcon, defaults.homeIcon);
    });

    test('applies a valid colour, link list and toggle', () {
      final config = DesignConfig.fromJson(const <String, Object?>{
        'colors': <String, Object?>{'background': '#102030'},
        'copy': <String, Object?>{
          'canopyLinks': <Object?>[
            <String, Object?>{'id': 'a', 'label': 'Alpha'},
          ],
        },
        'toggles': <String, Object?>{'showFlavourText': false},
      }, fallback: defaults);

      expect(config.colors.background, const Color(0xFF102030));
      expect(config.copy.canopyLinks, hasLength(1));
      expect(config.copy.canopyLinks.single.label, 'Alpha');
      expect(config.toggles.showFlavourText, isFalse);
      expect(config.toggles.showEntryCounter, isTrue);
    });
  });

  group('fromJson invalid values keep the fallback', () {
    test('invalid hex, #AARRGGBB, wrong types and unknown enums', () {
      final config = DesignConfig.fromJson(const <String, Object?>{
        'accent': 'magenta',
        'colors': <String, Object?>{
          'background': 'red',
          'surface': '#AA262A31',
          'border': 12,
          'textPrimary': '#GGGGGG',
        },
        'typography': <String, Object?>{
          'bodyFontSize': 'big',
          'titleFontWeight': 750,
          'taglineItalic': 'yes',
        },
        'layout': <String, Object?>{
          'homeAnchorAlignment': 'left',
          'flavourMaxLines': 'two',
        },
        'motion': <String, Object?>{'noticeFadeMs': 'fast'},
        'copy': <String, Object?>{
          'title': 42,
          'canopyLinks': <Object?>[
            <String, Object?>{'id': 'a'},
          ],
        },
        'spacing': 'not an object',
      }, fallback: defaults);

      expect(config.accent, defaults.accent);
      expect(config.colors.background, defaults.colors.background);
      expect(config.colors.surface, defaults.colors.surface);
      expect(config.colors.border, defaults.colors.border);
      expect(config.colors.textPrimary, defaults.colors.textPrimary);
      expect(config.typography.bodyFontSize, defaults.typography.bodyFontSize);
      expect(
        config.typography.titleFontWeight,
        defaults.typography.titleFontWeight,
      );
      expect(
        config.typography.taglineItalic,
        defaults.typography.taglineItalic,
      );
      expect(config.layout.homeAnchorAlignment, HomeAnchorAlignment.center);
      expect(config.layout.flavourMaxLines, defaults.layout.flavourMaxLines);
      expect(config.motion.noticeFadeMs, defaults.motion.noticeFadeMs);
      expect(config.copy.title, defaults.copy.title);
      expect(config.copy.canopyLinks, same(defaults.copy.canopyLinks));
      expect(
        config.spacing.screenHorizontal,
        defaults.spacing.screenHorizontal,
      );
    });

    test('colorFromHex accepts #RRGGBB only', () {
      expect(colorFromHex('#1C1F24'), const Color(0xFF1C1F24));
      expect(colorFromHex('#1c1f24'), const Color(0xFF1C1F24));
      expect(colorFromHex('#AA1C1F24'), isNull);
      expect(colorFromHex('1C1F24'), isNull);
      expect(colorFromHex('#FFF'), isNull);
    });
  });

  group('derived values', () {
    test('accentColor follows accent', () {
      expect(defaults.accentColor, defaults.colors.accentCrimson);
      expect(
        defaults.copyWith(accent: AccentChoice.purple).accentColor,
        defaults.colors.accentPurple,
      );
    });

    test('headerToSearchGap is 54 and recomputes', () {
      expect(defaults.headerToSearchGap, closeTo(54, 1e-9));
      final taller = defaults.copyWith(
        typography: defaults.typography.copyWith(bodyLineHeight: 2.0),
      );
      expect(taller.headerToSearchGap, closeTo(72, 1e-9));
    });

    test('titleTrackingPx is 23.4', () {
      expect(defaults.titleTrackingPx, closeTo(23.4, 1e-9));
    });

    test('width formulas match the plan table', () {
      expect(defaults.stageWidthFor(834), 760);
      expect(defaults.stageWidthFor(1194), 760);
      expect(defaults.stageWidthFor(507), 443);
      expect(defaults.bubbleWidthFor(760), 584);
      expect(defaults.bubbleWidthFor(443), closeTo(354.4, 1e-9));
      expect(defaults.titleBoxWidthFor(760), closeTo(729.6, 1e-9));
    });

    test('motion Duration getters', () {
      expect(defaults.motion.noticeFade, const Duration(milliseconds: 180));
      expect(defaults.motion.focusBorder, const Duration(milliseconds: 150));
    });
  });
}
