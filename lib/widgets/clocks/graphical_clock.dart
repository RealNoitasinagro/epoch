import 'package:flutter/material.dart';
import '../../app/layout_constants.dart';
import '../../l10n/app_localizations.dart';
import '../../models/time_value.dart';
import '../../settings/app_settings.dart';
import '../../time/fuzzy_time.dart';
import 'analog_clock.dart';
import 'binary_coded_decimal_clock.dart';
import 'binary_columns_clock.dart';
import 'fuzzy_clock.dart';
import 'seven_segment_clock.dart';

/// Builds the clock widget of a graphical [ValueType]. [focusSize] selects the
/// large variant of the Focus screen (bigger, without labels).
Widget buildGraphicalClock({
  required ValueType valueType,
  required DateTime now,
  required AppLocalizations l10n,
  required bool showSeconds,
  required bool hourFormat24,
  required Color segmentColor,
  Color? dotColor,
  bool focusSize = false,
  Color? dayQuarterColor,
  FuzzyTimeLevel fuzzyLevel = kDefaultFuzzyTimeLevel,
}) {
  return switch (valueType) {
    ValueType.sevenSegmentClock => SevenSegmentClock(
      now: now,
      l10n: l10n,
      digitHeight: focusSize
          ? kGraphicalSegmentClockHeightFocus
          : kGraphicalSegmentClockHeightDefault,
      showSeconds: showSeconds,
      hourFormat24: hourFormat24,
      color: segmentColor,
    ),
    ValueType.analogClock12h || ValueType.analogClock24h => AnalogClock(
      now: now,
      scale: valueType == ValueType.analogClock12h
          ? AnalogClockScale.twelveHour
          : AnalogClockScale.twentyFourHour,
      showSeconds: showSeconds,
      color: segmentColor,
      diameter: focusSize
          ? kGraphicalAnalogClockDiameterFocus
          : kGraphicalAnalogClockDiameterDefault,
    ),
    ValueType.fuzzyClock => FuzzyClock(
      now: now,
      level: fuzzyLevel,
      color: segmentColor,
      diameter: focusSize
          ? kGraphicalAnalogClockDiameterFocus
          : kGraphicalAnalogClockDiameterDefault,
    ),
    ValueType.binaryClockColumns => BinaryColumnsClock(
      now: now,
      l10n: l10n,
      dotSize: focusSize
          ? kGraphicalBinaryClockDotSizeFocus
          : kGraphicalBinaryClockDotSizeDefault,
      showSeconds: showSeconds,
      showLabels: !focusSize,
      dotColor: dotColor,
    ),
    ValueType.binaryClockBcd => BinaryCodedDecimalClock(
      now: now,
      l10n: l10n,
      dotSize: focusSize
          ? kGraphicalBinaryClockDotSizeFocus
          : kGraphicalBinaryClockDotSizeDefault,
      showSeconds: showSeconds,
      showLabels: !focusSize,
      dotColor: dotColor,
    ),
    _ => throw StateError('Unhandled graphical ValueType: $valueType'),
  };
}

/// Foreground color of the seven-segment clock for the theme setting.
Color graphicalClockColor(
  AppThemeMode themeMode,
  Brightness systemBrightness,
) => switch (themeMode) {
  AppThemeMode.light => Colors.black,
  AppThemeMode.dark => Colors.white,
  AppThemeMode.night => kColorNightRed,
  AppThemeMode.system =>
    systemBrightness == Brightness.dark ? Colors.white : Colors.black,
};
