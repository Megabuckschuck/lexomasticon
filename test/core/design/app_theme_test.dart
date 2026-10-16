import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/core/design/app_theme.dart';
import 'package:lexomasticon/core/design/design_config.dart';
import 'package:lexomasticon/core/design/design_defaults.dart';

void main() {
  const defaults = kDefaultDesignConfig;

  test('scaffold background comes from colors.background', () {
    final theme = AppTheme.from(defaults);
    expect(theme.scaffoldBackgroundColor, defaults.colors.background);
    expect(theme.brightness, Brightness.dark);
  });

  for (final accent in AccentChoice.values) {
    group('accent ${accent.name}', () {
      final config = defaults.copyWith(accent: accent);

      test('cursor and selection use the accent', () {
        final theme = AppTheme.from(config);
        expect(theme.textSelectionTheme.cursorColor, config.accentColor);
        expect(
          theme.textSelectionTheme.selectionColor,
          config.accentColor.withValues(
            alpha: config.colors.selectionOpacity,
          ),
        );
        expect(theme.colorScheme.primary, config.accentColor);
      });

      test('text buttons stay textSecondary', () {
        final theme = AppTheme.from(config);
        final foreground = theme.textButtonTheme.style!.foregroundColor!;
        expect(
          foreground.resolve(<WidgetState>{}),
          config.colors.textSecondary,
        );
        expect(
          foreground.resolve(<WidgetState>{WidgetState.pressed}),
          config.colors.textSecondary,
        );
      });
    });
  }
}
