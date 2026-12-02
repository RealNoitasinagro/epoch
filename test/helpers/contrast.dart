import 'dart:math' as math;
import 'dart:ui';

/// WCAG relative luminance of an opaque color.
double relativeLuminance(Color color) {
  double linear(double channel) => channel <= 0.03928
      ? channel / 12.92
      : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * linear(color.r) +
      0.7152 * linear(color.g) +
      0.0722 * linear(color.b);
}

/// WCAG contrast ratio (1 ... 21). Transparent foregrounds are blended
/// over [background] first.
double contrastRatio(Color foreground, Color background) {
  final opaque = Color.alphaBlend(foreground, background);
  final lighter = math.max(
    relativeLuminance(opaque),
    relativeLuminance(background),
  );
  final darker = math.min(
    relativeLuminance(opaque),
    relativeLuminance(background),
  );
  return (lighter + 0.05) / (darker + 0.05);
}
