import 'package:flutter/material.dart';
import 'layout_constants.dart';

const Color _defaultSeedColor = Colors.blueGrey;
const Color _nightRed = kColorNightRed;
const Color _nightRedDim = kColorNightRedDim;
const Color _nightRedDisabled = kColorNightRedDisabled;

/// The light theme of the app (default).
ThemeData buildLightTheme() => ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: _defaultSeedColor,
    brightness: Brightness.light,
  ),
  useMaterial3: true,
);

/// The dark theme of the app; also used by the screen shown when the app
/// cannot start, so that both look the same.
ThemeData buildDarkTheme() => ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: _defaultSeedColor,
    brightness: Brightness.dark,
  ),
  useMaterial3: true,
);

ThemeData buildNightTheme() => ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: Colors.black,
  disabledColor: _nightRedDisabled,
  colorScheme: ColorScheme.dark(
    surface: Colors.black,
    primary: _nightRed,
    onPrimary: Colors.black,
    secondary: _nightRed,
    onSecondary: Colors.black,
    onSurface: _nightRed,
    outline: _nightRedDim,
    outlineVariant: _nightRedDisabled,
  ),
  tabBarTheme: const TabBarThemeData(
    labelColor: _nightRed,
    unselectedLabelColor: _nightRedDim,
    indicatorColor: _nightRed,
  ),
  iconTheme: const IconThemeData(color: _nightRed),
  tooltipTheme: TooltipThemeData(decoration: BoxDecoration(color: _nightRed)),
  textTheme: const TextTheme(
    headlineSmall: TextStyle(color: _nightRed),
    bodyMedium: TextStyle(color: _nightRed),
    bodySmall: TextStyle(color: _nightRedDim),
    labelSmall: TextStyle(color: _nightRedDim),
    labelMedium: TextStyle(color: _nightRed),
  ),
  dividerTheme: const DividerThemeData(color: _nightRedDim),
  checkboxTheme: CheckboxThemeData(
    fillColor: WidgetStateProperty.all(_nightRed),
  ),
  switchTheme: SwitchThemeData(
    thumbColor: WidgetStateProperty.all(_nightRed),
    trackColor: WidgetStateProperty.all(_nightRedDim),
  ),
  useMaterial3: true,
);
