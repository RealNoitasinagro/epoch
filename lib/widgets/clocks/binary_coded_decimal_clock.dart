import 'package:flutter/material.dart';
import '../../app/layout_constants.dart';
import '../../l10n/app_localizations.dart';
import '../../time/time_utils.dart';

// BCD-style: two columns per unit (tens digit, units digit).
class BinaryCodedDecimalClock extends StatelessWidget {
  final DateTime now;
  final AppLocalizations l10n;
  final double dotSize;
  final bool showLabels;
  final bool showSeconds;

  const BinaryCodedDecimalClock({
    super.key,
    required this.now,
    required this.l10n,
    this.dotSize = kGraphicalBinaryClockDotSizeDefault,
    this.showLabels = true,
    this.showSeconds = true,
  });

  @override
  Widget build(BuildContext context) {
    final bcd = TimeUtils.bcdTime(now);
    final litColor = Theme.of(context).colorScheme.primary;
    final dimColor = Theme.of(context).colorScheme.outline;

    Widget bitColumn(String bits, int totalRows) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: bits
            .split('')
            .map(
              (b) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Container(
                  width: dotSize,
                  height: dotSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: b == '1'
                        ? litColor
                        : dimColor.withAlpha(kAlphaDisabled),
                    border: Border.all(
                      color: b == '1' ? litColor : dimColor,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            )
            .toList(),
      );
    }

    // Group header above two columns.
    Widget groupLabel(String label) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurface.withAlpha(kAlphaMuted),
        ),
        textAlign: TextAlign.center,
      ),
    );

    // BCD max rows: hourTens=2, hourUnits=4, minTens=3, minUnits=4, etc.
    // Tallest column is 4 bits.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Group headers.
        if (showLabels)
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(width: 50, child: groupLabel(l10n.labelHours)),
              const SizedBox(width: 8),
              SizedBox(width: 50, child: groupLabel(l10n.labelMinutes)),
              if (showSeconds) ...[
                const SizedBox(width: 8),
                SizedBox(width: 50, child: groupLabel(l10n.labelSeconds)),
              ],
            ],
          ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end, // align bottoms
          children: [
            bitColumn(bcd.hourTens, 2),
            SizedBox(width: dotSize * 0.25),
            bitColumn(bcd.hourUnits, 4),
            SizedBox(width: dotSize * 0.75),
            bitColumn(bcd.minTens, 3),
            SizedBox(width: dotSize * 0.25),
            bitColumn(bcd.minUnits, 4),
            if (showSeconds) ...[
              SizedBox(width: dotSize * 0.75),
              bitColumn(bcd.secTens, 3),
              SizedBox(width: dotSize * 0.25),
              bitColumn(bcd.secUnits, 4),
            ],
          ],
        ),
      ],
    );
  }
}
