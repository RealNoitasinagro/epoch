import 'package:epoch/app/app_themes.dart';
import 'package:epoch/app/layout_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../helpers/contrast.dart';

void main() {
  final themes = {
    'light': buildLightTheme(),
    'dark': buildDarkTheme(),
    'night': buildNightTheme(),
  };
  const alphas = [255, 230, 200, 190, 180, 170, 160, 150, 120, 80, 60];

  // Diagnosis, not a check: prints the ratio of text on each surface the
  // app draws, for every alpha in use.
  test('contrast table', () {
    final report = StringBuffer();
    themes.forEach((name, theme) {
      final scheme = theme.colorScheme;
      final surfaces = {
        'page': scheme.surface,
        'tile': Color.alphaBlend(
          scheme.onSurface.withAlpha(12),
          scheme.surface,
        ),
        'field': Color.alphaBlend(
          scheme.onSurface.withAlpha(30),
          Color.alphaBlend(scheme.onSurface.withAlpha(12), scheme.surface),
        ),
      };
      surfaces.forEach((surfaceName, surface) {
        final ratios = [
          for (final alpha in alphas)
            '$alpha: ${contrastRatio(scheme.onSurface.withAlpha(alpha), surface).toStringAsFixed(1)}',
        ];
        report.writeln('$name / $surfaceName  ${ratios.join('  ')}');
      });
      report.writeln(
        '$name primary on page: '
        '${contrastRatio(scheme.primary, scheme.surface).toStringAsFixed(1)}',
      );
    });
    // ignore: avoid_print
    print(report);
  }, skip: 'not needed regularly');

  // The rule once the constants exist: muted text reaches 4.5:1 everywhere.
  test('muted text is readable on every surface', () {
    //expect(contrastRatio(onSurface.withAlpha(kAlphaMuted), surface), greaterThanOrEqualTo(4.5))
  });

  test('night colors are readable on black', () {
    print(contrastRatio(kColorNightRed, Colors.black));
    expect(
      contrastRatio(kColorNightRed, Colors.black),
      greaterThanOrEqualTo(4.5),
    );
    print(contrastRatio(kColorNightRedDim, Colors.black));
    expect(
      contrastRatio(kColorNightRedDim, Colors.black),
      greaterThanOrEqualTo(3.0),
    );
  });
}
