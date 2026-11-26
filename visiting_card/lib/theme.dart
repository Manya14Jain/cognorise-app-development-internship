import 'package:flutter/material.dart';

const _brandSeedColor = Color(0xFF3949AB);
const _cardCornerRadius = 16.0;

/// The app's one theme, built for light or dark mode from a single seed
/// colour so both modes stay visually consistent.
ThemeData buildAppTheme(Brightness brightness) {
  final colors = ColorScheme.fromSeed(
    seedColor: _brandSeedColor,
    brightness: brightness,
  );
  return ThemeData(
    colorScheme: colors,
    fontFamily: 'Poppins',
    appBarTheme: AppBarTheme(
      centerTitle: true,
      backgroundColor: colors.surface,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_cardCornerRadius),
        side: BorderSide(color: colors.outlineVariant),
      ),
    ),
  );
}
