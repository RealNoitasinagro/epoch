import 'dart:ui';
import '../formatting/value_display.dart';
import '../formatting/value_format_settings.dart';
import '../l10n/app_localizations.dart';
import '../models/time_value.dart';

/// One display text per second, for every distinct value in [valueStrings]
/// (prefs strings, see [TimeValue.toPrefsString]); identical values are
/// computed once. Each frame is `[line1, line2, showsTwoEqualLines, label]`.
///  showsTwoEqualLines is either '1' or '', label can be ''.
/// Graphical and unreadable values are left out: the result has no entry
/// for them.
Map<String, List<List<String>>> computeFrames({
  required Iterable<String> valueStrings,
  required int startSecond,
  required int count,
  required ValueFormatSettings settings,
  required Locale locale,
}) {
  final l10n = lookupAppLocalizations(locale);
  final result = <String, List<List<String>>>{};
  for (final valueString in valueStrings.toSet()) {
    final timeValue = TimeValue.fromPrefsString(valueString);
    if (timeValue == null || timeValue.valueType.isGraphical) continue;
    result[valueString] = [
      for (var offset = 0; offset < count; offset++)
        _frameLines(
          timeValue,
          DateTime.fromMillisecondsSinceEpoch(
            (startSecond + offset) * Duration.millisecondsPerSecond,
          ),
          l10n,
          settings,
        ),
    ];
  }
  return result;
}

List<String> _frameLines(
  TimeValue timeValue,
  DateTime moment,
  AppLocalizations l10n,
  ValueFormatSettings settings,
) {
  final display = computeDisplay(
    timeValue,
    moment,
    l10n.localeName,
    l10n,
    settings: settings,
  );
  return [
    display.line1,
    display.line2,
    timeValue.valueType.showsTwoEqualLines ? '1' : '',
    timeValue.customLabel ?? '',
  ];
}
