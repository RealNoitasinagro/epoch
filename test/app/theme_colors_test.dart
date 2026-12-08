import 'package:epoch/app/app_themes.dart';
import 'package:epoch/app/theme_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../helpers/contrast.dart';

main() {
  final themes = {
    'light': buildLightTheme(),
    'dark': buildDarkTheme(),
    'night': buildNightTheme(),
  };

  group('secondary colors', () {
    test('muted text is readable on every surface', () {
      themes.forEach((name, theme) {
        final muted = mutedColorFor(
          theme.colorScheme,
          isNight: name == 'night',
        );
        final minimum = name == 'night' ? 3.0 : 4.5;
        surfacesOf(theme.colorScheme).forEach((surfaceName, surface) {
          expect(
            contrastRatio(muted, surface),
            greaterThanOrEqualTo(minimum),
            reason: '$name / $surfaceName',
          );
        });
      });
    });

    test('disabled elements stay visible, but weaker than muted text', () {
      themes.forEach((name, theme) {
        final isNight = name == 'night';
        final muted = mutedColorFor(theme.colorScheme, isNight: isNight);
        final disabled = disabledColorFor(theme.colorScheme, isNight: isNight);
        surfacesOf(theme.colorScheme).forEach((surfaceName, surface) {
          final reason = '$name / $surfaceName';
          expect(
            contrastRatio(disabled, surface),
            greaterThan(1.3),
            reason: reason,
          );
          expect(
            contrastRatio(disabled, surface),
            lessThan(contrastRatio(muted, surface)),
            reason: reason,
          );
        });
      });
    });
  });

  testWidgets('mutedColor without app state is the alpha color', (
    tester,
  ) async {
    late Color result;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildDarkTheme(),
        home: Builder(
          builder: (context) {
            result = mutedColor(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(result, mutedColorFor(buildDarkTheme().colorScheme, isNight: false));
  });
}
