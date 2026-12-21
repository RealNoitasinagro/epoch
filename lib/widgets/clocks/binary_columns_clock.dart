import 'package:flutter/material.dart';
import '../../app/layout_constants.dart';
import '../../app/theme_colors.dart';
import '../../l10n/app_localizations.dart';
import 'binary_dots_painter.dart';

// One column per unit (H, M, S), top-aligned, most significant bit at top.
class BinaryColumnsClock extends StatelessWidget {
  final DateTime now;
  final AppLocalizations l10n;
  final double dotSize;
  final bool showLabels;
  final bool showSeconds;
  final Color? dotColor;

  const BinaryColumnsClock({
    super.key,
    required this.now,
    required this.l10n,
    this.dotSize = kGraphicalBinaryClockDotSizeDefault,
    this.showLabels = true,
    this.showSeconds = true,
    this.dotColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final drawing = binaryColumnsDrawing(
      wallClock: now,
      showSeconds: showSeconds,
      dotSize: dotSize,
      litColor: dotColor ?? theme.colorScheme.primary,
      dimColor: dotColor?.withAlpha(kAlphaMuted) ?? theme.colorScheme.outline,
      l10n: showLabels ? l10n : null,
      labelStyle:
          theme.textTheme.labelSmall?.copyWith(color: mutedColor(context)) ??
          const TextStyle(),
    );
    return CustomPaint(size: drawing.size, painter: drawing.painter);
  }
}
