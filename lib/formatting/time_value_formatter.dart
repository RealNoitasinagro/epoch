import 'dart:ui';

import 'package:intl/intl.dart';
import 'package:numerus/numerus.dart';
import '../l10n/app_localizations.dart';
import '../models/time_value.dart';
import '../settings/app_settings.dart';
import '../time/fuzzy_time.dart';
import '../time/time_utils.dart';
import '../time/zone_abbreviations.dart';
import '../time/zone_rules.dart';
import '../time/zoned_moment.dart';
import 'fuzzy_time_words.dart';
import 'pattern_tokens.dart';
import 'time_pattern.dart';
import 'time_value_texts.dart';
import 'value_format_settings.dart';

class TimeValueFormatter {
  static const CommonRomanNumeralsConfig _romanNumeralsConfig =
      CommonRomanNumeralsConfig(nulla: 'N');
  static const _julianDatePrecision = 5;

  /// Computes the display string for a given TimeValue at a given moment.
  static String format(
    TimeValue timeValue,
    DateTime now,
    String locale, {
    ValueFormatSettings settings = const ValueFormatSettings(),
  }) {
    final hourFormat24 = settings.hourFormat24;
    final thousandsSep = settings.thousandsSep;
    final dateFormat = settings.dateFormat;
    final timeFormat = settings.timeFormat;
    final localIanaZone = settings.localIanaZone;
    final longitude = settings.longitude;
    final showOptionalPart = settings.showsOptionalPart(timeValue);
    final utcNow = now.toUtc();
    final remaining =
        timeValue.options.remaining && timeValue.valueType.supportsRemaining;

    // Zone-independent values.
    switch (timeValue.valueType) {
      // Technical
      case ValueType.unixSeconds:
        final v = TimeUtils.unixTimestamp(utcNow);
        return thousandsSep
            ? NumberFormat.decimalPattern(locale).format(v)
            : v.toString();
      case ValueType.tai:
        final v = TimeUtils.taiUnixTimestamp(utcNow);
        return thousandsSep
            ? NumberFormat.decimalPattern(locale).format(v)
            : v.toString();
      case ValueType.gps:
        final v = TimeUtils.gpsTime(utcNow);
        return thousandsSep
            ? NumberFormat.decimalPattern(locale).format(v)
            : v.toString();
      // Astronomical
      case ValueType.gmst:
        return hoursToHms(TimeUtils.gmst(utcNow));
      case ValueType.lmst:
        if (longitude == null) return '--:--:--';
        return TimeValueFormatter.hoursToHms(TimeUtils.lmst(utcNow, longitude));
      case ValueType.julianDate:
        return formatDecimal(
          TimeUtils.julianDate(utcNow),
          locale,
          _julianDatePrecision,
          thousandsSep: thousandsSep,
        );
      case ValueType.reducedJulianDate:
        return formatDecimal(
          TimeUtils.reducedJulianDate(utcNow),
          locale,
          _julianDatePrecision,
          thousandsSep: thousandsSep,
        );
      case ValueType.modifiedJulianDate:
        return formatDecimal(
          TimeUtils.modifiedJulianDate(utcNow),
          locale,
          _julianDatePrecision,
          thousandsSep: thousandsSep,
        );
      case ValueType.dublinJulianDate:
        return formatDecimal(
          TimeUtils.dublinJulianDate(utcNow),
          locale,
          _julianDatePrecision,
          thousandsSep: thousandsSep,
        );
      case ValueType.cnesJulianDate:
        return formatDecimal(
          TimeUtils.cnesJulianDate(utcNow),
          locale,
          _julianDatePrecision,
          thousandsSep: thousandsSep,
        );
      case ValueType.ccsdsJulianDate:
        return formatDecimal(
          TimeUtils.ccsdsJulianDate(utcNow),
          locale,
          _julianDatePrecision,
          thousandsSep: thousandsSep,
        );
      case ValueType.modifiedJulianDate2000:
        return formatDecimal(
          TimeUtils.modifiedJulianDate2000(utcNow),
          locale,
          _julianDatePrecision,
          thousandsSep: thousandsSep,
        );
      // Curiosities
      case ValueType.swatchBeats:
        final double beats = remaining
            ? TimeUtils.swatchBeatsRemaining(utcNow)
            : TimeUtils.swatchBeats(utcNow);
        // Hidden decimals are cut off, not rounded.
        final beatsText = formatDecimal(
          showOptionalPart ? beats : beats.floorToDouble(),
          locale,
          showOptionalPart ? 2 : 0,
          thousandsSep: thousandsSep,
        );
        return remaining ? beatsText : '@$beatsText'; // @ marks a moment
      case ValueType.newEarthTime:
        final double degrees = remaining
            ? TimeUtils.newEarthTimeDegreesRemaining(utcNow)
            : TimeUtils.newEarthTimeDegrees(utcNow);
        return '${showOptionalPart ? formatDecimal(degrees, locale, 2, thousandsSep: false) : degrees.toInt()}°';
      case ValueType.doomsdayClock:
        if (remaining) {
          return formatDuration(TimeUtils.doomsdaySecondsToMidnight(utcNow));
        }
        final secondOfDay = TimeUtils.doomsdayClockSecondOfDay(utcNow);
        return formatTime(
          hourFormat24,
          secondOfDay ~/ 3600,
          (secondOfDay % 3600) ~/ 60,
          secondOfDay % 60,
          tzSuffix: null,
        );
      default:
        break;
    }

    // Zone-dependent values.
    final moment = ZonedMoment.of(timeValue, utcNow, localIanaZone);
    final wallClock = moment.wallClock;
    final tzLabel = localizeTimezoneAbbr(moment.abbreviation, locale);
    final utcOffset = formatUtcOffset(
      moment.offset,
      withUtcPrefix: true,
      typographicMinus: true,
    );
    final tzSuffix = '$tzLabel (${utcOffset})';
    final timePattern = showOptionalPart
        ? timePatternWithSeconds(timeFormat)
        : timePatternWithoutSeconds(timeFormat);

    switch (timeValue.valueType) {
      // Civil
      case ValueType.date:
        return formatDate(locale, wallClock, pattern: dateFormat);
      case ValueType.time:
        if (remaining) {
          final left = TimeUtils.remainingSeconds(moment.dayProgress);
          return '${formatDuration(left, pattern: timePattern)} $tzSuffix';
        }
        return formatTime(
          hourFormat24,
          wallClock.hour,
          wallClock.minute,
          wallClock.second,
          tzSuffix: tzSuffix,
          pattern: timePattern,
        );
      case ValueType.dateTime:
        return formatDateTime(
          hourFormat24,
          locale,
          wallClock,
          tzSuffix,
          datePattern: dateFormat,
          timePattern: timePattern,
        );
      case ValueType.daySecond:
        final value = remaining
            ? TimeUtils.remainingSeconds(moment.dayProgress)
            : moment.dayProgress.elapsedSeconds;
        String formattedValue = thousandsSep
            ? NumberFormat.decimalPattern(locale).format(value)
            : value.toString();
        formattedValue += ' $tzSuffix';
        return formattedValue;
      case ValueType.dayMinute:
        final dayMinute = remaining
            ? TimeUtils.dayMinuteRemaining(moment.dayProgress)
            : TimeUtils.dayMinute(moment.dayProgress);
        String formattedValue = thousandsSep
            ? NumberFormat.decimalPattern(locale).format(dayMinute.minutes)
            : dayMinute.minutes.toString();
        if (showOptionalPart) {
          formattedValue += ':${dayMinute.seconds.toString().padLeft(2, '0')}';
        }
        formattedValue += ' $tzSuffix';
        return formattedValue;
      case ValueType.dayPercent:
        final percent = remaining
            ? TimeUtils.dayPercentRemaining(moment.dayProgress)
            : TimeUtils.dayPercent(moment.dayProgress);
        // Hidden decimals are cut off, not rounded: 99.9 % is not yet 100 %.
        final formattedPercent = showOptionalPart
            ? formatDecimal(percent, locale, 3, thousandsSep: false)
            : formatDecimal(
                percent.floorToDouble(),
                locale,
                0,
                thousandsSep: false,
              );
        return '$formattedPercent $tzSuffix';
      // Curiosities
      case ValueType.decimalTime:
        final decimalTime = remaining
            ? TimeUtils.decimalTimeRemaining(moment.dayProgress)
            : TimeUtils.decimalTime(moment.dayProgress);
        final decimalTimeText = _decimalTimeText(
          decimalTime,
          showSeconds: showOptionalPart,
        );
        return '$decimalTimeText $tzSuffix';
      case ValueType.binaryClockString:
        return binaryTimeString(wallClock, showSeconds: showOptionalPart);
      case ValueType.octalTime:
        return _secondsInBase(moment.dayProgress.elapsedSeconds, 8, 6);
      case ValueType.hexadecimalTime:
        return _hexadecimalText(moment.dayProgress.elapsedSeconds);
      case ValueType.romanNumeralsTime:
        return romanNumeralsTime(
          hourFormat24,
          wallClock,
          showSeconds: showOptionalPart,
        );
      case ValueType.fuzzyTime:
        final level = timeValue.options.effectiveFuzzyLevel;
        final l10n = lookupAppLocalizations(Locale(locale.split('_').first));
        return fuzzyTimeText(quantizeFuzzyTime(wallClock, level), level, l10n);
      case ValueType.sevenSegmentClock:
      case ValueType.analogClock12h:
      case ValueType.analogClock24h:
      case ValueType.binaryClockBcd:
      case ValueType.binaryClockColumns:
      default:
        return '';
    }
  }

  /// Formats a fractional hour value as HH:MM:SS.
  static String hoursToHms(double hours) {
    final total = (hours * 3600).round();
    final h = (total ~/ 3600) % 24;
    final m = (total % 3600) ~/ 60;
    final s = total % 60;
    return '${h.toString().padLeft(2, '0')}:'
        '${m.toString().padLeft(2, '0')}:'
        '${s.toString().padLeft(2, '0')}';
  }

  /// Formats HH:MM:SS back to decimal hours, or null if there is an error.
  static double? hmsToHours(String hms) {
    final parts = hms.split(':');
    if (parts.length != 3) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final s = int.tryParse(parts[2]);
    if (h == null || m == null || s == null) return null;
    return h + m / 60.0 + s / 3600.0;
  }

  /// Format a date to EEE, yyyy-MMM-dd, e. g. "Tue, 2026-05-12".
  static String formatDate(
    String locale,
    DateTime dt, {
    String pattern = kDatePatternIso,
  }) => formatDatePattern(dt, pattern, locale);

  static String formatTime(
    bool hourFormat24,
    int hour,
    int minute,
    int second, {
    String? tzSuffix,
    String pattern = kTimePatternFull,
  }) {
    final dt = DateTime(2000, 1, 1, hour, minute, second);
    final timeStr = formatTimePattern(dt, pattern, hourFormat24: hourFormat24);
    final period = !hourFormat24 ? (hour < 12 ? ' AM' : ' PM') : '';
    return tzSuffix != null ? '$timeStr$period $tzSuffix' : '$timeStr$period';
  }

  static String formatDateTime(
    bool hourFormat24,
    String locale,
    DateTime dt,
    String? tzSuffix, {
    String datePattern = kDatePatternIso,
    String timePattern = kTimePatternFull,
  }) {
    String formattedDate = formatDate(locale, dt, pattern: datePattern);
    String formattedTime = formatTime(
      hourFormat24,
      dt.hour,
      dt.minute,
      dt.second,
      tzSuffix: tzSuffix,
      pattern: timePattern,
    );
    return '$formattedDate $formattedTime';
  }

  /// The value of every date token for [dt]. The keys are exactly the tokens
  /// a date pattern may contain (see [datePatternWorstCase]).
  static Map<String, String> dateTokenValues(DateTime dt, String locale) {
    final monthLong = DateFormat('MMMM', locale).format(dt);
    final monthShort = DateFormat('MMM', locale).format(dt);
    final weekDayLong = DateFormat('EEEE', locale).format(dt);
    final weekDayShort = DateFormat('EEE', locale).format(dt);
    return {
      'YYYY': dt.year.toString().padLeft(4, '0'),
      'YY': (dt.year % 100).toString().padLeft(2, '0'),
      'MMMM': monthLong,
      'MMM': monthShort,
      'MM': dt.month.toString().padLeft(2, '0'),
      'M': dt.month.toString(),
      'EEEE': weekDayLong,
      'EEE': weekDayShort,
      'DD': dt.day.toString().padLeft(2, '0'),
      'D': dt.day.toString(),
    };
  }

  /// The value of every time token for [dt]; the keys are the tokens of a
  /// time pattern (see [timePatternWorstCase]).
  static Map<String, String> timeTokenValues(
    DateTime dt, {
    bool hourFormat24 = true,
  }) {
    final displayHour = hourFormat24
        ? dt.hour
        : (dt.hour % 12 == 0 ? 12 : dt.hour % 12);
    return {
      'HH': displayHour.toString().padLeft(2, '0'),
      'H': displayHour.toString(),
      'mm': dt.minute.toString().padLeft(2, '0'),
      'ss': dt.second.toString().padLeft(2, '0'),
    };
  }

  /// A duration as text in the pattern of a time: the hours are those of the
  /// duration (up to 26 on a day with a clock change), no AM/PM.
  static String formatDuration(
    int totalSeconds, {
    String pattern = kTimePatternFull,
  }) => applyPatternTokens(pattern, durationTokenValues(totalSeconds));

  /// The value of every time token for a duration; the keys are those of
  /// [timePatternWorstCase].
  static Map<String, String> durationTokenValues(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    return {
      'HH': hours.toString().padLeft(2, '0'),
      'H': hours.toString(),
      'mm': ((totalSeconds % 3600) ~/ 60).toString().padLeft(2, '0'),
      'ss': (totalSeconds % 60).toString().padLeft(2, '0'),
    };
  }

  static String formatDatePattern(DateTime dt, String pattern, String locale) =>
      applyPatternTokens(pattern, dateTokenValues(dt, locale));

  static String formatTimePattern(
    DateTime dt,
    String pattern, {
    bool hourFormat24 = true,
  }) => applyPatternTokens(
    pattern,
    timeTokenValues(dt, hourFormat24: hourFormat24),
  );

  /// Returns a double formatted to a given number of decimal digits.
  static String formatDecimal(
    double value,
    String locale,
    int decimals, {
    bool thousandsSep = true,
  }) {
    final fmt = NumberFormat.decimalPatternDigits(
      locale: locale,
      decimalDigits: decimals,
    );
    fmt.minimumFractionDigits = decimals;
    if (!thousandsSep) fmt.turnOffGrouping();
    return fmt.format(value);
  }

  /// Adds longitude to the LMST label.
  static String lmstLabelWithLon(
    AppLocalizations l10n,
    TimeValue timeValue,
    double? longitude,
  ) {
    String locale = l10n.localeName;
    if (longitude == null) return timeValue.localizedDisplayLabel(l10n);
    final dir = longitude >= 0 ? 'E' : 'W';
    final deg = formatDecimal(longitude.abs(), locale, 2, thousandsSep: false);
    return '${timeValue.localizedDisplayLabel(l10n)} ($deg° $dir)';
  }

  static String _decimalTimeText(
    ({int hours, int minutes, int seconds}) decimalTime, {
    required bool showSeconds,
  }) {
    final hoursAndMinutes =
        '${decimalTime.hours}\u02b0'
        '${decimalTime.minutes.toString().padLeft(2, '0')}\u1d50';
    if (!showSeconds) return hoursAndMinutes;
    return '$hoursAndMinutes'
        '${decimalTime.seconds.toString().padLeft(2, '0')}\u02e2';
  }

  /// Binary clock string representation, e.g. "10:110000:10111".
  static String binaryTimeString(
    DateTime wallClock, {
    bool showSeconds = true,
  }) {
    final bin = TimeUtils.binaryTime(wallClock);
    if (!showSeconds) return [bin.hours, bin.minutes].join(':');
    return [bin.hours, bin.minutes, bin.seconds].join(':');
  }

  /// Seconds since midnight in the given base, zero-padded to a fixed width.
  static String _secondsInBase(int seconds, int base, int digits) {
    return seconds.toRadixString(base).padLeft(digits, '0').toUpperCase();
  }

  /// Seconds since midnight in base 16, grouped in pairs from the right,
  /// e.g. "1_51_7F".
  static String _hexadecimalText(int seconds) {
    final hex = _secondsInBase(seconds, 16, 5);
    final buffer = StringBuffer();
    for (var index = 0; index < hex.length; index++) {
      if (index > 0 && (hex.length - index) % 2 == 0) buffer.write('_');
      buffer.write(hex[index]);
    }
    return buffer.toString();
  }

  /// Roman numerals time: time shown in Roman numerals. N for zeros.
  static String romanNumeralsTime(
    bool hourFormat24,
    DateTime wallClock, {
    bool showSeconds = true,
  }) {
    final displayHour = hourFormat24
        ? wallClock.hour
        : (wallClock.hour % 12 == 0 ? 12 : wallClock.hour % 12);
    final period = hourFormat24 ? '' : (wallClock.hour < 12 ? ' AM' : ' PM');
    final fields =
        [displayHour, wallClock.minute, if (showSeconds) wallClock.second].map(
          (value) => _centered(
            value.toRomanNumeralString(config: _romanNumeralsConfig) ?? '--',
          ),
        );
    return '${fields.join(':')}$period';
  }

  // Fixed width (longest numeral: XXXVIII = 7), centered; extra space goes left.
  static String _centered(String text, {int width = 7}) {
    final padding = width - text.length;
    if (padding <= 0) return text;
    return text.padLeft(text.length + (padding + 1) ~/ 2).padRight(width);
  }
}
