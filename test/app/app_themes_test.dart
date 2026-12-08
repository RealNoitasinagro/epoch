import 'package:epoch/app/app_themes.dart';
import 'package:epoch/app/layout_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // ── helpers ──
  ({
    String? family,
    double? size,
    FontWeight? weight,
    double? spacing,
    double? height,
  })
  shapeOf(TextStyle? style) => (
    family: style?.fontFamily,
    size: style?.fontSize,
    weight: style?.fontWeight,
    spacing: style?.letterSpacing,
    height: style?.height,
  );

  List<TextStyle?> stylesOf(TextTheme t) => [
    t.displayLarge,
    t.displayMedium,
    t.displaySmall,
    t.headlineLarge,
    t.headlineMedium,
    t.headlineSmall,
    t.titleLarge,
    t.titleMedium,
    t.titleSmall,
    t.bodyLarge,
    t.bodyMedium,
    t.bodySmall,
    t.labelLarge,
    t.labelMedium,
    t.labelSmall,
  ];

  test('themes differ in color, never in the shape of text', () {
    final dark = stylesOf(buildDarkTheme().textTheme);
    for (final other in [buildLightTheme(), buildNightTheme()]) {
      final styles = stylesOf(other.textTheme);
      for (var index = 0; index < dark.length; index++) {
        expect(
          shapeOf(styles[index]),
          shapeOf(dark[index]),
          reason: 'style $index',
        );
      }
    }
  });

  test('the night theme dims what is disabled in red, not in grey', () {
    expect(buildNightTheme().disabledColor, kColorNightRedDisabled);
  });
}
