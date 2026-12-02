// Universal tile with fixed height, three-layer structure.
// Handles text values, graphical clocks, and edit mode uniformly.
import 'package:flutter/material.dart';
import '../../app/layout_constants.dart';
import '../../l10n/app_localizations.dart';

class ValueTile extends StatelessWidget {
  final String label;
  final Widget content; // text field or graphical clock
  final List<Widget?> actionSlots; // always 3 slots
  static const double textTileHeight = 88.0;
  static const double graphicTileHeight = 222.0; // fits 6 bit rows
  final double? height; // null = textTileHeight
  final bool showZoneIndicator;
  final IconData?
  dstStatusIndicator; // null, or originally Icons.wb_sunny_outlined, Icons.brightness_3
  final bool showPinnedIndicator; // timezoneClockChangeMode != auto

  const ValueTile({
    super.key,
    required this.label,
    required this.content,
    required this.actionSlots,
    this.height,
    this.showZoneIndicator = true,
    this.dstStatusIndicator,
    this.showPinnedIndicator = false,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final tileBackground = colorScheme.onSurface.withAlpha(kAlphaTileFill);
    final l10n = AppLocalizations.of(context)!;

    return Container(
      height: height ?? textTileHeight,
      decoration: BoxDecoration(
        color: tileBackground,
        borderRadius: BorderRadius.circular(kTileBorderRadius),
      ),
      padding: const EdgeInsets.fromLTRB(
        kTabHorizontalPadding,
        kTabVerticalPadding,
        kTabHorizontalPadding,
        kTabVerticalPadding,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Text(
                      label,
                      style: textTheme.labelSmall?.copyWith(
                        letterSpacing: 1.5,
                        color: colorScheme.onSurface.withAlpha(kAlphaMuted),
                      ),
                    ),
                    if (showZoneIndicator) ...[
                      const SizedBox(width: 4),
                      Tooltip(
                        child: Icon(
                          kIconTimeZoneIndicator,
                          size: kIconSizeLabel,
                          color: colorScheme.onSurface.withAlpha(kAlphaMuted),
                        ),
                        message: l10n.hintZoneIndicator,
                      ),
                    ],
                    if (dstStatusIndicator != null) ...[
                      const SizedBox(width: 4),
                      Tooltip(
                        child: Icon(
                          dstStatusIndicator,
                          size: kIconSizeLabel,
                          color: colorScheme.onSurface.withAlpha(kAlphaMuted),
                        ),
                        message: dstStatusIndicator == kIconDstActive
                            ? l10n.hintDstStatusIndicatorActive
                            : l10n.hintDstStatusIndicatorInactive,
                      ),
                    ],
                    if (showPinnedIndicator) ...[
                      const SizedBox(width: 4),
                      Tooltip(
                        child: Icon(
                          kIconPinnedIndicator,
                          size: kIconSizeLabel,
                          color: colorScheme.onSurface.withAlpha(kAlphaMuted),
                        ),
                        message: l10n.hintPinnedIndicator,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Expanded(child: content),
              ],
            ),
          ),
          _ActionArea(slots: actionSlots),
        ],
      ),
    );
  }
}

class TextValueContent extends StatelessWidget {
  final String line1;
  final String line2;
  final VoidCallback? onDoubleTap;
  final Color? dayQuarterColor; // not: night mode, zone-independent values
  final bool equalLines;

  const TextValueContent({
    super.key,
    required this.line1,
    this.line2 = '',
    this.onDoubleTap,
    this.dayQuarterColor,
    this.equalLines = false,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    final container = Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colorScheme.onSurface.withAlpha(kAlphaFieldFill),
        borderRadius: BorderRadius.circular(kTileBorderRadius),
        border: dayQuarterColor != null
            ? Border(
                left: BorderSide(
                  color: dayQuarterColor!,
                  width: kDayQuarterColorIndicatorWidth,
                ),
              )
            : Border(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            line1,
            style: textTheme.bodyLarge?.copyWith(
              fontFamily: fontFamilyDefault,
              fontWeight: FontWeight.w500,
              height: 1.2,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (line2.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              line2,
              style: equalLines
                  ? textTheme.bodyLarge?.copyWith(
                      fontFamily: fontFamilyDefault,
                      fontWeight: FontWeight.w500,
                      height: 1.2,
                    )
                  : textTheme.bodyMedium?.copyWith(
                      fontFamily: fontFamilyDefault,
                      color: colorScheme.onSurface.withAlpha(kAlphaMuted),
                      height: 1.2,
                    ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
    if (onDoubleTap == null) return container;
    return GestureDetector(onDoubleTap: onDoubleTap, child: container);
  }
}

class GraphicValueContent extends StatelessWidget {
  final Widget clock;
  final VoidCallback? onDoubleTap;
  final Color? dayQuarterColor; // not: night mode, zone-independent values

  const GraphicValueContent({
    super.key,
    required this.clock,
    this.onDoubleTap,
    this.dayQuarterColor,
  });

  @override
  Widget build(BuildContext context) {
    final container = Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).colorScheme.onSurface.withAlpha(kAlphaFieldFill),
        borderRadius: BorderRadius.circular(kTileBorderRadius),
        border: dayQuarterColor != null
            ? Border(
                left: BorderSide(
                  color: dayQuarterColor!,
                  width: kDayQuarterColorIndicatorWidth,
                ),
              )
            : Border(),
      ),
      child: FittedBox(
        alignment: Alignment.centerLeft,
        fit: BoxFit.scaleDown,
        child: clock,
      ),
    );
    if (onDoubleTap == null) return container;
    return GestureDetector(onDoubleTap: onDoubleTap, child: container);
  }
}

// Fixed-width action area: always 3 slots, some may be invisible.
class _ActionArea extends StatelessWidget {
  final List<Widget?> slots; // null = invisible placeholder

  const _ActionArea({required this.slots});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: slots
          .map(
            (slot) => SizedBox(
              width: 40,
              height: 40,
              child: slot ?? const SizedBox.shrink(),
            ),
          )
          .toList(),
    );
  }
}
