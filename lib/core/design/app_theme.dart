import 'package:flutter/material.dart';

import 'package:lexomasticon/core/design/design_config.dart';

/// Maps a [DesignConfig] onto Material's [ThemeData] so Material internals
/// (cursor, selection, button foregrounds) follow the config. Derived only:
/// no values of its own.
abstract final class AppTheme {
  static ThemeData from(DesignConfig config) {
    final colors = config.colors;
    final accent = config.accentColor;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: config.typography.fontFamily,
      scaffoldBackgroundColor: colors.background,
      colorScheme: ColorScheme.dark(
        primary: accent,
        onPrimary: colors.textPrimary,
        secondary: accent,
        surface: colors.surface,
        onSurface: colors.textPrimary,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: accent,
        selectionColor: accent.withValues(alpha: colors.selectionOpacity),
        selectionHandleColor: accent,
      ),
      // Material 3 TextButtons take their text colour from foregroundColor,
      // which would otherwise default to the accent (colorScheme.primary).
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.textSecondary,
          overlayColor: colors.textPrimary.withValues(
            alpha: colors.pressedOverlayOpacity,
          ),
          minimumSize: Size.square(config.sizes.minTapTarget),
          padding: EdgeInsets.symmetric(
            horizontal: config.spacing.buttonPaddingH,
          ),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll<Color>(colors.surface),
          side: WidgetStatePropertyAll<BorderSide>(
            BorderSide(
              color: colors.menuBorder,
              width: config.sizes.familyBoxBorderWidth,
            ),
          ),
          shape: WidgetStatePropertyAll<OutlinedBorder>(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                config.sizes.familyBoxCornerRadius,
              ),
            ),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(color: colors.menuBorder),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
    );
  }
}
