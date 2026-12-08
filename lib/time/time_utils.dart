import 'package:timezone/timezone.dart' as tz;
import 'package:week_number/iso.dart';
import 'effective_clock.dart';
import 'zone_rules.dart';

/// Progress of a local day: seconds since its start, and its real length
/// (82,800 or 90,000 seconds on days with a clock change;
/// Lord Howe: 84,600 or 88,200).
typedef DayProgress = ({int elapsedSeconds, int dayLengthSeconds});

const julianDatePrecision = 5;

class TimeUtils {
  static const int secondsPerNormalDay = 24 * 60 * 60; // 86400

  /// TAI − UTC at the start of 1972, when UTC was defined as it is today.
  static const _taiMinusUtcAtStartOf1972 = 10;

  /// TAI − GPS time, constant by definition.
  static const _taiMinusGpsSeconds = 19;

  /// First UTC moment after each inserted leap second (year, month).
  /// All 27 insertions to date; none are scheduled, abolition in 2027.
  static final List<DateTime> _leapSecondBoundaries = [
    for (final (year, month) in const [
      (1972, 7),
      (1973, 1),
      (1974, 1),
      (1975, 1),
      (1976, 1),
      (1977, 1),
      (1978, 1),
      (1979, 1),
      (1980, 1),
      (1981, 7),
      (1982, 7),
      (1983, 7),
      (1985, 7),
      (1988, 1),
      (1990, 1),
      (1991, 1),
      (1992, 7),
      (1993, 7),
      (1994, 7),
      (1996, 1),
      (1997, 7),
      (1999, 1),
      (2006, 1),
      (2009, 1),
      (2012, 7),
      (2015, 7),
      (2017, 1),
    ])
      DateTime.utc(year, month),
  ];

  static const _reducedJulianDateOffset = 2400000.0;
  static const _modifiedJulianDateOffset = 2400000.5;
  static const _dublinJulianDateOffset = 2415020.0;
  static const _cnesJulianDateOffset = 2433282.5;
  static const _ccsdsJulianDateOffset = 2436204.5;
  static const _modifiedJulianDate2000Offset = 2451544.5;

  // ── Time calculation ───────────────────────────────────────────────────────

  static int dayOfYear(DateTime wallClock) => wallClock.ordinalDate;

  static int isoWeekNumber(DateTime wallClock) => wallClock.weekNumber;

  /// Returns TZDateTime for a given IANA time zone.
  static tz.TZDateTime inZone(DateTime utc, String ianaZone) {
    try {
      final location = tz.getLocation(ianaZone);
      return tz.TZDateTime.from(utc, location);
    } catch (_) {
      // Fallback for outdated/unknown zones:
      return tz.TZDateTime.from(utc, tz.UTC);
    }
  }

  /// Abbreviated time zone from TZDateTime, e. g. "CEST", "EST".
  static String tzAbbr(tz.TZDateTime dt) => dt.timeZone.abbreviation;

  /// Returns true/false for a given time zone independently of current date.
  static bool hasDaylightSavingTime(
    String ianaZone, {
    DateTime? referenceUtc,
  }) =>
      zoneRulesAt(
        ianaZone,
        referenceUtc ?? EffectiveClock.now().toUtc(),
      )?.hasDst ??
      false;

  /// Returns the summer or winter/standard offset for a given IANA time zone.
  static ({Duration offset, String abbreviation})? daylightOrStandardOffset(
    String ianaZone,
    bool dst, {
    DateTime? referenceUtc,
  }) {
    final rules = zoneRulesAt(
      ianaZone,
      referenceUtc ?? EffectiveClock.now().toUtc(),
    );
    if (rules == null || !rules.hasDst) return null;
    return dst
        ? (offset: rules.dstOffset, abbreviation: rules.dstAbbr)
        : (offset: rules.standardOffset, abbreviation: rules.standardAbbr);
  }

  /// Returns the DateTime of the next clock change for a ianaZone.
  static DateTime? nextDstTransition(String ianaZone, DateTime afterUtc) {
    return nextDstTransitions(ianaZone, afterUtc, count: 1).firstOrNull;
  }

  /// Returns a list of DateTime for the next n clock changes for a ianaZone.
  static List<DateTime> nextDstTransitions(
    String ianaZone,
    DateTime afterUtc, {
    int count = 4,
  }) {
    try {
      final loc = tz.getLocation(ianaZone);
      final afterUtcMs = afterUtc.millisecondsSinceEpoch;
      final result = <DateTime>[];
      for (final t in loc.transitionAt) {
        if (t <= afterUtcMs) continue;
        final at = DateTime.fromMillisecondsSinceEpoch(t, isUtc: true);
        if (!_changesClock(loc, at)) continue;
        result.add(at);
        if (result.length >= count) break;
      }
      return result;
    } catch (_) {
      return [];
    }
  }

  /// The package data ends with a pseudo-transition (2038-01-19 03:14:08 UTC)
  /// into the very same state; real changes alter offset, DST flag or abbreviation.
  static bool _changesClock(tz.Location loc, DateTime transitionUtc) {
    final before = tz.TZDateTime.from(
      transitionUtc.subtract(const Duration(seconds: 1)),
      loc,
    ).timeZone;
    final after = tz.TZDateTime.from(transitionUtc, loc).timeZone;
    return before.offset != after.offset ||
        before.isDst != after.isDst ||
        before.abbreviation != after.abbreviation;
  }

  /// Returns the timezone abbreviations immediately before and after
  /// a DST transition, e.g. ('CEST', 'CET').
  static ({String before, String after}) dstTransitionAbbreviations(
    String ianaZone,
    DateTime transitionUtc,
  ) {
    try {
      final loc = tz.getLocation(ianaZone);
      final before = tz.TZDateTime.from(
        transitionUtc.subtract(const Duration(hours: 1)),
        loc,
      ).timeZone.abbreviation;
      final after = tz.TZDateTime.from(
        transitionUtc.add(const Duration(hours: 1)),
        loc,
      ).timeZone.abbreviation;
      return (before: before, after: after);
    } catch (_) {
      return (before: '?', after: '?');
    }
  }

  /// Wall-clock readings in [ianaZone] directly before and after a clock change
  /// at [transitionUtc], e.g. 03:00:00 -> 02:00:00 for Berlin in autumn (so
  /// 02:00:00-02:59:59 occurs twice) or 02:00:00 -> 03:00:00 in spring (so
  /// 02:00:00-02:59:59 does not exist). The returned DateTimes are UTC-kind.
  static ({
    DateTime before,
    DateTime after,
    Duration offsetBefore,
    Duration offsetAfter,
  })
  wallClockAroundTransition(String ianaZone, DateTime transitionUtc) {
    final offsetBefore = inZone(
      transitionUtc.subtract(const Duration(seconds: 1)),
      ianaZone,
    ).timeZoneOffset;
    final offsetAfter = inZone(transitionUtc, ianaZone).timeZoneOffset;
    return (
      before: transitionUtc.add(offsetBefore),
      after: transitionUtc.add(offsetAfter),
      offsetBefore: offsetBefore,
      offsetAfter: offsetAfter,
    );
  }

  /// Seconds elapsed since the start of the local day, and the real length of
  /// that day in [ianaZone]: 82,800 or 90,000 on days with a clock change.
  /// A midnight skipped by a clock change resolves to the transition instant,
  /// so that day simply starts later.
  static DayProgress dayProgressInZone(DateTime utc, String ianaZone) {
    tz.Location location;
    try {
      location = tz.getLocation(ianaZone);
    } catch (_) {
      location = tz.UTC; // same fallback as inZone()
    }
    final moment = tz.TZDateTime.from(utc, location);
    final dayStart = tz.TZDateTime(
      location,
      moment.year,
      moment.month,
      moment.day,
    );
    final nextDayStart = tz.TZDateTime(
      location,
      moment.year,
      moment.month,
      moment.day + 1,
    );
    return (
      elapsedSeconds: moment.difference(dayStart).inSeconds,
      dayLengthSeconds: nextDayStart.difference(dayStart).inSeconds,
    );
  }

  /// For fixed offsets (UTC, pinned standard or summer time) every day has
  /// exactly 86,400 seconds.
  static DayProgress dayProgressFixedOffset(DateTime wallClock) {
    return (
      elapsedSeconds: _secondsSinceMidnight(wallClock),
      dayLengthSeconds: secondsPerNormalDay,
    );
  }

  // ── What is left of the day ────────────────────────────────────────────────

  /// Seconds until the end of the local day: its length at the start, 1 in
  /// its last second.
  static int remainingSeconds(DayProgress dayProgress) =>
      dayProgress.dayLengthSeconds - dayProgress.elapsedSeconds;

  static ({int minutes, int seconds}) dayMinuteRemaining(
    DayProgress dayProgress,
  ) {
    final left = remainingSeconds(dayProgress);
    return (minutes: left ~/ 60, seconds: left % 60);
  }

  static double dayPercentRemaining(DayProgress dayProgress) =>
      remainingSeconds(dayProgress) / dayProgress.dayLengthSeconds * 100;

  /// Decimal time left in the day: together with the elapsed decimal time it
  /// adds up to 10h 00m 00s.
  static ({int hours, int minutes, int seconds}) decimalTimeRemaining(
    DayProgress dayProgress,
  ) {
    final decimalSeconds = 100000 - _elapsedDecimalSeconds(dayProgress);
    return (
      hours: decimalSeconds ~/ 10000,
      minutes: (decimalSeconds % 10000) ~/ 100,
      seconds: decimalSeconds % 100,
    );
  }

  static double swatchBeatsRemaining(DateTime utc) => 1000 - swatchBeats(utc);

  static double newEarthTimeDegreesRemaining(DateTime utc) =>
      360 - newEarthTimeDegrees(utc);

  // ── Value Type functions ───────────────────────────────────────────────────

  static int _secondsSinceMidnight(DateTime wallClock) {
    return wallClock.hour * 3600 + wallClock.minute * 60 + wallClock.second;
  }

  /// Day minute: whole minutes since the start of the day, plus the
  /// remaining seconds.
  static ({int minutes, int seconds}) dayMinute(DayProgress dayProgress) {
    return (
      minutes: dayProgress.elapsedSeconds ~/ 60,
      seconds: dayProgress.elapsedSeconds % 60,
    );
  }

  /// Percentage of the day that has elapsed.
  static double dayPercent(DayProgress dayProgress) {
    return dayProgress.elapsedSeconds / dayProgress.dayLengthSeconds * 100;
  }

  /// Unix timestamp in seconds.
  static int unixTimestamp(DateTime utc) =>
      utc.toUtc().millisecondsSinceEpoch ~/ 1000;

  /// TAI − UTC in seconds at the given moment. Before 1972 UTC had no leap
  /// seconds in today's sense; the 1972 value is used as an approximation.
  static int taiMinusUtcSeconds(DateTime utc) {
    final moment = utc.toUtc();
    final insertedLeapSeconds = _leapSecondBoundaries
        .where((boundary) => !boundary.isAfter(moment))
        .length;
    return _taiMinusUtcAtStartOf1972 + insertedLeapSeconds;
  }

  /// TAI: Unix time plus the leap seconds inserted so far.
  static int taiUnixTimestamp(DateTime utc) =>
      unixTimestamp(utc) + taiMinusUtcSeconds(utc);

  /// GPS time: seconds since 1980-01-06 00:00:00 UTC, including the leap
  /// seconds inserted since then (GPS itself has none).
  static int gpsTime(DateTime utc) {
    final gpsEpoch = DateTime.utc(1980, 1, 6);
    final leapSecondsSinceGpsEpoch =
        taiMinusUtcSeconds(utc) - _taiMinusGpsSeconds;
    return utc.toUtc().difference(gpsEpoch).inSeconds +
        leapSecondsSinceGpsEpoch;
  }

  /// Greenwich Mean Sidereal Time (GMST) in hours (0–24).
  /// Based on the IAU 1982 formula, accurate to ~0.1s for dates near J2000.
  static double gmst(DateTime utc) {
    final jd = julianDate(utc.toUtc());
    // Julian centuries since J2000.0
    final t = (jd - 2451545.0) / 36525.0;
    // GMST in seconds at 0h UT
    double gmstSec =
        24110.54841 +
        8640184.812866 * t +
        0.093104 * t * t -
        6.2e-6 * t * t * t;
    // Add UT seconds elapsed today.
    final ut = utc.toUtc();
    final secondsToday =
        ut.hour * 3600 + ut.minute * 60 + ut.second + ut.millisecond / 1000.0;
    gmstSec += secondsToday * 1.00273790935;
    // Normalize to 0–24h.
    final hours = (gmstSec / 3600.0) % 24.0;
    return hours < 0 ? hours + 24.0 : hours;
  }

  /// Local Mean Sidereal Time (LMST) for a given longitude (in deg).
  static double lmst(DateTime utc, double longitudeDeg) {
    final gmstHours = gmst(utc);
    // LMST = GMST + longitude/15
    final lmstHours = (gmstHours + longitudeDeg / 15.0) % 24.0;
    return lmstHours < 0 ? lmstHours + 24.0 : lmstHours;
  }

  /// Julian Date for a given UTC DateTime.
  static double julianDate(DateTime utc) {
    final y = utc.year;
    final mo = utc.month;
    final d =
        utc.day +
        (utc.hour + utc.minute / 60.0 + utc.second / 3600.0 - 12.0) / 24.0;
    final a = ((14 - mo) / 12).floor();
    final yy = y + 4800 - a;
    final mm = mo + 12 * a - 3;
    return d +
        ((153 * mm + 2) / 5).floor() +
        365 * yy +
        (yy / 4).floor() -
        (yy / 100).floor() +
        (yy / 400).floor() -
        32045;
  }

  /// Reduced Julian Date: RJD = JD - 2400000
  static double reducedJulianDate(DateTime utc) =>
      julianDate(utc.toUtc()) - _reducedJulianDateOffset;

  /// Modified Julian Date: MJD = JD - 2400000.5
  static double modifiedJulianDate(DateTime utc) =>
      julianDate(utc.toUtc()) - _modifiedJulianDateOffset;

  /// Dublin Julian Date: DJD = JD - 2415020
  static double dublinJulianDate(DateTime utc) =>
      julianDate(utc.toUtc()) - _dublinJulianDateOffset;

  /// CNES Julian Date: CNES JD = JD - 2433282.5
  static double cnesJulianDate(DateTime utc) =>
      julianDate(utc.toUtc()) - _cnesJulianDateOffset;

  /// CCSDS Julian Date: CCSDS JD = JD - 2436204.5
  static double ccsdsJulianDate(DateTime utc) =>
      julianDate(utc.toUtc()) - _ccsdsJulianDateOffset;

  /// Modified Julian Date 2000: MJD2000 = JD - 2451544.5 / MJD - 51544
  static double modifiedJulianDate2000(DateTime utc) =>
      julianDate(utc.toUtc()) - _modifiedJulianDate2000Offset;

  /// Decimal seconds of the day that have elapsed (0 ... 99,999), relative to
  /// the real length of the day.
  static int _elapsedDecimalSeconds(DayProgress dayProgress) {
    final fractionOfDay =
        dayProgress.elapsedSeconds / dayProgress.dayLengthSeconds;
    return (fractionOfDay * 100000).round() % 100000;
  }

  /// Decimal time (French Revolutionary time): the day has 10 decimal hours
  /// of 100 decimal minutes of 100 decimal seconds, whatever its real length.
  static ({int hours, int minutes, int seconds}) decimalTime(
    DayProgress dayProgress,
  ) {
    final decimalSeconds = _elapsedDecimalSeconds(dayProgress);
    return (
      hours: decimalSeconds ~/ 10000,
      minutes: (decimalSeconds % 10000) ~/ 100,
      seconds: decimalSeconds % 100,
    );
  }

  /// Swatch Internet Time (.beat): 1 day = 1000 beats, based on UTC+1.
  static double swatchBeats(DateTime utc) {
    final bmt = utc.toUtc().add(const Duration(hours: 1));
    final seconds = bmt.hour * 3600 + bmt.minute * 60 + bmt.second;
    return seconds / 86.4; // 86400s / 1000 beats
  }

  /// New Earth Time / degree time: the UTC day as 0-360 degrees,
  /// 1 degree = 240 seconds (86400s / 360).
  static double newEarthTimeDegrees(DateTime utc) {
    final secondsSinceMidnight = _secondsSinceMidnight(utc.toUtc());
    return secondsSinceMidnight / secondsPerNormalDay * 360;
  }

  static String _toBin(int n, int width) =>
      n.toRadixString(2).padLeft(width, '0');

  /// Binary clock representation: hours, minutes, seconds as binary strings.
  static ({String hours, String minutes, String seconds}) binaryTime(
    DateTime wallClock,
  ) {
    return (
      hours: _toBin(wallClock.hour, 5),
      minutes: _toBin(wallClock.minute, 6),
      seconds: _toBin(wallClock.second, 6),
    );
  }

  /// BCD (two-column) binary clock: each decimal digit as separate 4-bit value.
  /// Returns pairs (tens, units) for hours, minutes, seconds.
  static ({
    String hourTens,
    String hourUnits,
    String minTens,
    String minUnits,
    String secTens,
    String secUnits,
  })
  bcdTime(DateTime wallClock) {
    return (
      hourTens: _toBin(wallClock.hour ~/ 10, 2),
      hourUnits: _toBin(wallClock.hour % 10, 4),
      minTens: _toBin(wallClock.minute ~/ 10, 3),
      minUnits: _toBin(wallClock.minute % 10, 4),
      secTens: _toBin(wallClock.second ~/ 10, 3),
      secUnits: _toBin(wallClock.second % 10, 4),
    );
  }

  /// Doomsday Clock settings: year -> seconds to midnight. A setting applies
  /// from 1 January of its year until the next entry (simplification: changes
  /// within a year are not modelled). Source: the timeline at
  /// https://en.wikipedia.org/wiki/Doomsday_Clock – verify when adding entries.
  /// Last check for accuracy of hardcoded values: 2026-10-27.
  static const Map<int, int> _doomsdaySecondsToMidnightByYear = {
    1969: 600,
    1972: 720,
    1974: 540,
    1980: 420,
    1981: 240,
    1984: 180,
    1988: 360,
    1990: 600,
    1991: 1020,
    1995: 840,
    1998: 540,
    2002: 420,
    2007: 300,
    2010: 360,
    2012: 300,
    2015: 180,
    2017: 150,
    2018: 120,
    2020: 100,
    2023: 90,
    2025: 89,
    2026: 85,
  };

  /// Seconds to midnight at the given moment; the latest known setting
  /// applies to all dates after the last table entry.
  static int doomsdaySecondsToMidnight(DateTime utc) {
    final year = utc.toUtc().year;
    final settingYear = _doomsdaySecondsToMidnightByYear.keys.lastWhere(
      (candidate) => candidate <= year,
      orElse: () => _doomsdaySecondsToMidnightByYear.keys.first,
    );
    return _doomsdaySecondsToMidnightByYear[settingYear]!;
  }

  /// The Doomsday Clock as seconds since midnight (23:5x:xx) at the given moment.
  static int doomsdayClockSecondOfDay(DateTime utc) {
    return secondsPerNormalDay - doomsdaySecondsToMidnight(utc);
  }

  // ── Inverse functions: value -> UTC moment ─────────────────────────────────

  static DateTime fromUnixTimestamp(int seconds) =>
      DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);

  /// Inverse of [taiUnixTimestamp]. TAI - UTC is a step function of the UTC
  /// moment, so the offset in force is found by walking the leap second
  /// table: a boundary applies once the TAI value reaches the first TAI value
  /// after it. The TAI value of the leap second itself (there is no 23:59:60
  /// in a DateTime) continues at the following midnight.
  static DateTime fromTaiUnixTimestamp(int taiSeconds) {
    var offset = _taiMinusUtcAtStartOf1972;
    for (final boundary in _leapSecondBoundaries) {
      final firstTaiAfterBoundary = unixTimestamp(boundary) + offset + 1;
      if (taiSeconds < firstTaiAfterBoundary) break;
      offset++;
    }
    return fromUnixTimestamp(taiSeconds - offset);
  }

  /// Inverse of [gpsTime]: GPS time is TAI (on the Unix scale) minus the Unix
  /// time of the GPS epoch and minus 19 seconds.
  static DateTime fromGpsTime(int gpsSeconds) => fromTaiUnixTimestamp(
    gpsSeconds + unixTimestamp(DateTime.utc(1980, 1, 6)) + _taiMinusGpsSeconds,
  );

  /// Julian date to a UTC moment, rounded to the second.
  static DateTime fromJulianDate(double julianDateValue) {
    const julianDateOfUnixEpoch = 2440587.5;
    final milliseconds =
        ((julianDateValue - julianDateOfUnixEpoch) *
                Duration.millisecondsPerDay)
            .round();
    final rounded = (milliseconds / 1000).round() * 1000;
    return DateTime.fromMillisecondsSinceEpoch(rounded, isUtc: true);
  }

  static DateTime fromReducedJulianDate(double v) =>
      fromJulianDate(v + _reducedJulianDateOffset);

  static DateTime fromModifiedJulianDate(double v) =>
      fromJulianDate(v + _modifiedJulianDateOffset);

  static DateTime fromDublinJulianDate(double v) =>
      fromJulianDate(v + _dublinJulianDateOffset);

  static DateTime fromCnesJulianDate(double v) =>
      fromJulianDate(v + _cnesJulianDateOffset);

  static DateTime fromCcsdsJulianDate(double v) =>
      fromJulianDate(v + _ccsdsJulianDateOffset);

  static DateTime fromModifiedJulianDate2000(double v) =>
      fromJulianDate(v + _modifiedJulianDate2000Offset);
}
