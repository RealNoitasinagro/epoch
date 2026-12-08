import 'package:epoch/time/time_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tzl;
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUpAll(() => tzl.initializeTimeZones());

  // Civil

  group('TimeUtils.dayProgressFixedOffset', () {
    test('midnight, noon and the last second of a normal day', () {
      expect(TimeUtils.dayProgressFixedOffset(DateTime.utc(2026, 1, 1)), (
        elapsedSeconds: 0,
        dayLengthSeconds: 86400,
      ));
      expect(TimeUtils.dayProgressFixedOffset(DateTime.utc(2026, 1, 1, 12)), (
        elapsedSeconds: 43200,
        dayLengthSeconds: 86400,
      ));
      expect(
        TimeUtils.dayProgressFixedOffset(DateTime.utc(2026, 1, 1, 23, 59, 59)),
        (elapsedSeconds: 86399, dayLengthSeconds: 86400),
      );
    });
  });

  group('values derived from the day progress', () {
    const noonOfNormalDay = (elapsedSeconds: 43200, dayLengthSeconds: 86400);
    const lastSecondOf25HourDay = (
      elapsedSeconds: 89999,
      dayLengthSeconds: 90000,
    );
    const after24HoursOf25HourDay = (
      elapsedSeconds: 86400,
      dayLengthSeconds: 90000,
    );

    test('day percent relates to the real day length', () {
      expect(TimeUtils.dayPercent(noonOfNormalDay), 50.0);
      expect(
        TimeUtils.dayPercent(after24HoursOf25HourDay),
        closeTo(96.0, 0.0001),
      );
    });

    test('day minute', () {
      expect(TimeUtils.dayMinute(noonOfNormalDay), (minutes: 720, seconds: 0));
      expect(TimeUtils.dayMinute(lastSecondOf25HourDay), (
        minutes: 1499,
        seconds: 59,
      ));
    });

    test('decimal time is a share of the real day length', () {
      expect(TimeUtils.decimalTime(noonOfNormalDay), (
        hours: 5,
        minutes: 0,
        seconds: 0,
      ));
      expect(TimeUtils.decimalTime(lastSecondOf25HourDay), (
        hours: 9,
        minutes: 99,
        seconds: 99,
      ));
    });
  });

  group('TimeUtils.dayOfYear', () {
    test('January 1 = day 1', () {
      expect(TimeUtils.dayOfYear(DateTime(2026, 1, 1)), equals(1));
    });

    test('December 31 non-leap year = 365', () {
      expect(TimeUtils.dayOfYear(DateTime(2026, 12, 31)), equals(365));
    });

    test('December 31 leap year = 366', () {
      expect(TimeUtils.dayOfYear(DateTime(2024, 12, 31)), equals(366));
    });

    test('June 10 2026 = day 161', () {
      expect(TimeUtils.dayOfYear(DateTime(2026, 6, 10)), equals(161));
    });
  });

  group('TimeUtils.isoWeekNumber', () {
    test('2026-01-01 is week 1', () {
      expect(TimeUtils.isoWeekNumber(DateTime(2026, 1, 1)), equals(1));
    });

    test('2026-06-10 is week 24', () {
      expect(TimeUtils.isoWeekNumber(DateTime(2026, 6, 10)), equals(24));
    });

    test('2015-12-31 is week 53 of 2015', () {
      // Edge case: last day of year in week 53
      expect(TimeUtils.isoWeekNumber(DateTime(2015, 12, 31)), equals(53));
    });

    test('2016-01-01 is week 53 of 2015', () {
      // Edge case: first days of year can be in previous year's last week
      expect(TimeUtils.isoWeekNumber(DateTime(2016, 1, 1)), equals(53));
    });
  });

  // Technical

  group('TimeUtils.unixTimestamp', () {
    test('UNIX epoch = 0', () {
      final epoch = DateTime.utc(1970, 1, 1, 0, 0, 0);
      expect(TimeUtils.unixTimestamp(epoch), equals(0));
    });

    test('2001-09-09 01:46:40 UTC = 1000000000', () {
      final dt = DateTime.utc(2001, 9, 9, 1, 46, 40);
      expect(TimeUtils.unixTimestamp(dt), equals(1000000000));
    });
  });

  group('TimeUtils.taiMinusUtcSeconds', () {
    test('10 s when UTC started in 1972', () {
      expect(TimeUtils.taiMinusUtcSeconds(DateTime.utc(1972, 1, 1)), 10);
      expect(
        TimeUtils.taiMinusUtcSeconds(DateTime.utc(1972, 6, 30, 23, 59, 59)),
        10,
      );
    });
    test('each inserted leap second adds one', () {
      expect(TimeUtils.taiMinusUtcSeconds(DateTime.utc(1972, 7, 1)), 11);
      expect(TimeUtils.taiMinusUtcSeconds(DateTime.utc(1999, 1, 1)), 32);
      expect(
        TimeUtils.taiMinusUtcSeconds(DateTime.utc(2016, 12, 31, 23, 59, 59)),
        36,
      );
    });
    test('37 s since 2017-01-01 (all 27 leap seconds counted)', () {
      expect(TimeUtils.taiMinusUtcSeconds(DateTime.utc(2017, 1, 1)), 37);
      expect(TimeUtils.taiMinusUtcSeconds(DateTime.utc(2026, 10, 23)), 37);
    });
  });

  group('TimeUtils.taiUnixTimestamp', () {
    test('TAI is 37 seconds ahead of Unix today', () {
      final dt = DateTime.utc(2026, 1, 1);
      expect(TimeUtils.taiUnixTimestamp(dt) - TimeUtils.unixTimestamp(dt), 37);
    });
  });

  group('TimeUtils.gpsTime', () {
    test('GPS epoch = 0', () {
      expect(TimeUtils.gpsTime(DateTime.utc(1980, 1, 6)), equals(0));
    });
    test('GPS is 18 seconds ahead of Unix-based elapsed time today', () {
      final dt = DateTime.utc(2026, 1, 1);
      final elapsed = dt.difference(DateTime.utc(1980, 1, 6)).inSeconds;
      expect(TimeUtils.gpsTime(dt) - elapsed, 18);
    });
    test('leap second in 1981 shifts GPS by one', () {
      final before = DateTime.utc(1981, 6, 30, 23, 59, 59);
      final after = DateTime.utc(1981, 7, 1);
      final elapsedSeconds = after.difference(before).inSeconds; // 1
      expect(
        TimeUtils.gpsTime(after) - TimeUtils.gpsTime(before),
        elapsedSeconds + 1,
      );
    });
  });

  // Astronomical

  group('TimeUtils.gmst', () {
    test('J2000.0 epoch GMST is approximately 18h 45m', () {
      // J2000.0: 2000-01-01 12:00:00 UTC
      // GMST at J2000.0 is known: ~280.46° = 18.697h
      final j2000 = DateTime.utc(2000, 1, 1, 12, 0, 0);
      final result = TimeUtils.gmst(j2000);
      expect(result, closeTo(18.697, 0.05));
    });

    test('GMST advances ~24.0657h per solar day', () {
      final t1 = DateTime.utc(2026, 6, 10, 12, 0, 0);
      final t2 = DateTime.utc(2026, 6, 11, 12, 0, 0);
      final diff = (TimeUtils.gmst(t2) - TimeUtils.gmst(t1) + 24.0) % 24.0;
      // Sidereal day is ~23h 56m = 23.9345h, so GMST gains ~0.0657h/day
      expect(diff, closeTo(0.0657, 0.001));
    });

    test('GMST is between 0 and 24', () {
      final dt = DateTime.utc(2026, 6, 10, 15, 30, 0);
      final result = TimeUtils.gmst(dt);
      expect(result, greaterThanOrEqualTo(0.0));
      expect(result, lessThan(24.0));
    });
  });

  group('TimeUtils.lmst', () {
    test('LMST at longitude 0 equals GMST', () {
      final dt = DateTime.utc(2026, 6, 10, 12, 0, 0);
      expect(TimeUtils.lmst(dt, 0.0), closeTo(TimeUtils.gmst(dt), 0.0001));
    });

    test('LMST at longitude 180 is GMST + 12h mod 24', () {
      final dt = DateTime.utc(2026, 6, 10, 12, 0, 0);
      final gmst = TimeUtils.gmst(dt);
      final lmst = TimeUtils.lmst(dt, 180.0);
      expect(lmst, closeTo((gmst + 12.0) % 24.0, 0.0001));
    });

    test('LMST at negative longitude (West)', () {
      final dt = DateTime.utc(2026, 6, 10, 12, 0, 0);
      final lmst = TimeUtils.lmst(dt, -74.0); // New York
      expect(lmst, greaterThanOrEqualTo(0.0));
      expect(lmst, lessThan(24.0));
    });

    test('LMST wraps around 24h correctly', () {
      // LMST should never be negative or >= 24
      for (var lon = -180.0; lon <= 180.0; lon += 30.0) {
        final result = TimeUtils.lmst(DateTime.utc(2026, 1, 1), lon);
        expect(result, greaterThanOrEqualTo(0.0));
        expect(result, lessThan(24.0));
      }
    });
  });

  group('TimeUtils.julianDate', () {
    test('J2000.0 epoch = 2451545.0', () {
      final j2000 = DateTime.utc(2000, 1, 1, 12, 0, 0);
      expect(TimeUtils.julianDate(j2000), closeTo(2451545.0, 0.0001));
    });

    test('Unix epoch = 2440587.5', () {
      final unixEpoch = DateTime.utc(1970, 1, 1, 0, 0, 0);
      expect(TimeUtils.julianDate(unixEpoch), closeTo(2440587.5, 0.0001));
    });
  });

  group('TimeUtils.reducedJulianDate', () {
    test('RJD = JD - 2400000', () {
      final dt = DateTime.utc(2000, 1, 1, 12, 0, 0);
      final jd = TimeUtils.julianDate(dt);
      final rjd = TimeUtils.reducedJulianDate(dt);
      expect(rjd, closeTo(jd - 2400000, 0.0001));
    });
  });

  group('TimeUtils.modifiedJulianDate', () {
    test('MJD = JD - 2400000.5', () {
      final dt = DateTime.utc(2000, 1, 1, 12, 0, 0);
      final jd = TimeUtils.julianDate(dt);
      final mjd = TimeUtils.modifiedJulianDate(dt);
      expect(mjd, closeTo(jd - 2400000.5, 0.0001));
    });
  });

  group('TimeUtils.dublinJulianDate', () {
    test('DJD = JD - 2415020', () {
      final dt = DateTime.utc(2000, 1, 1, 12, 0, 0);
      final jd = TimeUtils.julianDate(dt);
      final djd = TimeUtils.dublinJulianDate(dt);
      expect(djd, closeTo(jd - 2415020, 0.0001));
    });
  });

  group('TimeUtils.cnesJulianDate', () {
    test('CNES JD = JD - 2433282.5', () {
      final dt = DateTime.utc(2000, 1, 1, 12, 0, 0);
      final jd = TimeUtils.julianDate(dt);
      final cnesjd = TimeUtils.cnesJulianDate(dt);
      expect(cnesjd, closeTo(jd - 2433282.5, 0.0001));
    });
  });

  group('TimeUtils.ccsdsJulianDate', () {
    test('CCSDS JD = JD - 2436204.5', () {
      final dt = DateTime.utc(2000, 1, 1, 12, 0, 0);
      final jd = TimeUtils.julianDate(dt);
      final ccsdsjd = TimeUtils.ccsdsJulianDate(dt);
      expect(ccsdsjd, closeTo(jd - 2436204.5, 0.0001));
    });
  });

  group('TimeUtils.modifiedJulianDate2000', () {
    test('MJD2000 at J2000.0 epoch = 0.0', () {
      // J2000.0: 2000-01-01 00:00:00 UTC (MJD2000 starts at midnight)
      final j2000 = DateTime.utc(2000, 1, 1, 0, 0, 0);
      expect(TimeUtils.modifiedJulianDate2000(j2000), closeTo(0.0, 0.0001));
    });

    test('MJD2000 = MJD - 51544', () {
      final dt = DateTime.utc(2026, 6, 10, 12, 0, 0);
      final mjd = TimeUtils.modifiedJulianDate(dt);
      final mjd2000 = TimeUtils.modifiedJulianDate2000(dt);
      expect(mjd2000, closeTo(mjd - 51544.0, 0.0001));
    });
  });

  // Curiosities

  group('TimeUtils.swatchBeats', () {
    test('returns value between 0 and 1000', () {
      final dt = DateTime.utc(2026, 5, 1, 12, 0, 0);
      final beats = TimeUtils.swatchBeats(dt);
      expect(beats, greaterThanOrEqualTo(0.0));
      expect(beats, lessThan(1000.0));
    });

    test('midnight BMT (23:00 UTC) = 0 beats', () {
      // BMT = UTC+1, so midnight BMT = 23:00 UTC
      final dt = DateTime.utc(2026, 1, 1, 23, 0, 0);
      expect(TimeUtils.swatchBeats(dt), closeTo(0.0, 0.1));
    });
  });

  group('TimeUtils.newEarthTimeDegrees', () {
    test('midnight = 0°', () {
      expect(
        TimeUtils.newEarthTimeDegrees(DateTime.utc(2026, 1, 1, 0, 0, 0)),
        closeTo(0.0, 0.001),
      );
    });

    test('noon = 180°', () {
      expect(
        TimeUtils.newEarthTimeDegrees(DateTime.utc(2026, 1, 1, 12, 0, 0)),
        closeTo(180.0, 0.001),
      );
    });

    test('one second before midnight ≈ 360°', () {
      final deg = TimeUtils.newEarthTimeDegrees(
        DateTime.utc(2026, 1, 1, 23, 59, 59),
      );
      expect(deg, greaterThan(359.9));
      expect(deg, lessThan(360.0));
    });

    test('quarter day = 90°', () {
      expect(
        TimeUtils.newEarthTimeDegrees(DateTime.utc(2026, 1, 1, 6, 0, 0)),
        closeTo(90.0, 0.001),
      );
    });
  });

  group('TimeUtils.doomsdaySecondsToMidnight', () {
    test('1970 still shows the setting of 1969 (10 minutes)', () {
      expect(
        TimeUtils.doomsdaySecondsToMidnight(DateTime.utc(1970, 1, 1)),
        600,
      );
    });

    test('a setting applies from 1 January of its year', () {
      expect(
        TimeUtils.doomsdaySecondsToMidnight(DateTime.utc(2016, 12, 31)),
        180,
      );
      expect(
        TimeUtils.doomsdaySecondsToMidnight(DateTime.utc(2017, 1, 1)),
        150,
      );
      expect(
        TimeUtils.doomsdaySecondsToMidnight(DateTime.utc(2018, 1, 1)),
        120,
      );
    });

    test('the latest setting applies to all later dates', () {
      expect(TimeUtils.doomsdaySecondsToMidnight(DateTime.utc(2037, 6, 1)), 85);
    });

    test('second of day for the 2026 setting and for the 1991 maximum', () {
      expect(
        TimeUtils.doomsdayClockSecondOfDay(DateTime.utc(2026, 10, 24)),
        86315,
      ); // 23:58:35
      expect(
        TimeUtils.doomsdayClockSecondOfDay(DateTime.utc(1991, 6, 1)),
        85380,
      ); // 23:43:00
    });
  });

  // Other

  group('TimeUtils.hasDaylightSavingTime', () {
    test('Europe/Berlin has DST', () {
      expect(TimeUtils.hasDaylightSavingTime('Europe/Berlin'), isTrue);
    });

    test('Europe/Paris has DST', () {
      expect(TimeUtils.hasDaylightSavingTime('Europe/Paris'), isTrue);
    });

    test('America/New_York has DST', () {
      expect(TimeUtils.hasDaylightSavingTime('America/New_York'), isTrue);
    });

    test('Australia/Lord_Howe has DST', () {
      // Lord Howe Island: +00:30 offset DST, unusual
      expect(TimeUtils.hasDaylightSavingTime('Australia/Lord_Howe'), isTrue);
    });

    test('Asia/Tokyo has no DST', () {
      expect(TimeUtils.hasDaylightSavingTime('Asia/Tokyo'), isFalse);
    });

    test('UTC has no DST', () {
      expect(TimeUtils.hasDaylightSavingTime('UTC'), isFalse);
    });

    test('America/Bogota has no DST', () {
      expect(TimeUtils.hasDaylightSavingTime('America/Bogota'), isFalse);
    });

    test('Europe/Moscow has no DST', () {
      expect(TimeUtils.hasDaylightSavingTime('Europe/Moscow'), isFalse);
    });
  });

  group('TimeUtils.daylightOrStandardOffset', () {
    test('Berlin standard time is UTC+01:00 / CET', () {
      final info = TimeUtils.daylightOrStandardOffset('Europe/Berlin', false);
      expect(info, isNotNull);
      expect(info!.offset, equals(const Duration(hours: 1)));
      expect(info.abbreviation, equals('CET'));
    });

    test('Berlin daylight time is UTC+02:00 / CEST', () {
      final info = TimeUtils.daylightOrStandardOffset('Europe/Berlin', true);
      expect(info, isNotNull);
      expect(info!.offset, equals(const Duration(hours: 2)));
      expect(info.abbreviation, equals('CEST'));
    });

    test('New York standard time is UTC-05:00 / EST', () {
      final info = TimeUtils.daylightOrStandardOffset(
        'America/New_York',
        false,
      );
      expect(info, isNotNull);
      expect(info!.offset, equals(const Duration(hours: -5)));
      expect(info.abbreviation, equals('EST'));
    });

    test('New York daylight time is UTC-04:00 / EDT', () {
      final info = TimeUtils.daylightOrStandardOffset('America/New_York', true);
      expect(info, isNotNull);
      expect(info!.offset, equals(const Duration(hours: -4)));
      expect(info.abbreviation, equals('EDT'));
    });

    test('Tokyo returns null (no DST)', () {
      expect(TimeUtils.daylightOrStandardOffset('Asia/Tokyo', false), isNull);
      expect(TimeUtils.daylightOrStandardOffset('Asia/Tokyo', true), isNull);
    });

    test('Lord Howe DST offset is +30min relative to standard', () {
      final std = TimeUtils.daylightOrStandardOffset(
        'Australia/Lord_Howe',
        false,
      );
      final dst = TimeUtils.daylightOrStandardOffset(
        'Australia/Lord_Howe',
        true,
      );
      expect(std, isNotNull);
      expect(dst, isNotNull);
      final diff = dst!.offset - std!.offset;
      expect(diff, equals(const Duration(minutes: 30)));
    });

    test('Troll DST offset is +120min relative to standard', () {
      final std = TimeUtils.daylightOrStandardOffset('Antarctica/Troll', false);
      final dst = TimeUtils.daylightOrStandardOffset('Antarctica/Troll', true);
      expect(std, isNotNull);
      expect(dst, isNotNull);
      final diff = dst!.offset - std!.offset;
      expect(diff, equals(const Duration(minutes: 120)));
    });
  });

  group('TimeUtils.nextDstTransition', () {
    test('Berlin CEST -> CET 2026', () {
      final transition = TimeUtils.nextDstTransition(
        'Europe/Berlin',
        DateTime.utc(2026, 9, 30),
      );
      // Clocks go back: 3:00 CEST (UTC+2) = 1:00 UTC
      expect(transition, equals(DateTime.utc(2026, 10, 25, 1, 0, 0)));
    });

    test('Berlin CET -> CEST 2027', () {
      // After the October 2026 transition, next is spring 2027
      final transition = TimeUtils.nextDstTransition(
        'Europe/Berlin',
        DateTime.utc(2026, 10, 26),
      );
      // Clocks go forward: last Sunday March = 28.03.2027, 2:00 CET (UTC+1) = 1:00 UTC
      expect(transition, equals(DateTime.utc(2027, 3, 28, 1, 0, 0)));
    });

    test('no transition for UTC', () {
      expect(
        TimeUtils.nextDstTransition('UTC', DateTime.utc(2026, 1, 1)),
        isNull,
      );
    });

    test('no transition for Tokyo', () {
      expect(
        TimeUtils.nextDstTransition('Asia/Tokyo', DateTime.utc(2026, 1, 1)),
        isNull,
      );
    });

    test('no transition found after last entry returns null', () {
      // After 2037 there are no more entries in the timezone package:
      expect(
        TimeUtils.nextDstTransition('Europe/Berlin', DateTime.utc(2038, 1, 1)),
        isNull,
      );
    });

    test('transition found when exactly at afterUtc boundary', () {
      // Should return next transition AFTER the given time, not at it:
      final transition = DateTime.utc(2026, 10, 25, 1, 0, 0);
      final result = TimeUtils.nextDstTransition('Europe/Berlin', transition);
      // Should return 2027 spring transition, not 2026 itself:
      expect(result, isNot(equals(transition)));
      expect(result!.isAfter(transition), isTrue);
    });

    test('New York EDT -> EST 2026', () {
      final next = TimeUtils.nextDstTransition(
        'America/New_York',
        DateTime.utc(2026, 10, 1),
      );
      // First Sunday November 2026 = Nov 1, 02:00 EST = 07:00 UTC
      expect(next, equals(DateTime.utc(2026, 11, 1, 6, 0, 0)));
    });

    test('Lord Howe Island transition detected', () {
      // Lord Howe: +30min DST, transitions in April and October
      final dt = DateTime.utc(2026, 9, 30);
      final transition = TimeUtils.nextDstTransition('Australia/Lord_Howe', dt);
      expect(transition, isNotNull);
      // Should be in October (southern hemisphere spring)
      expect(transition!.month, equals(10));
    });

    test('Lord Howe transition has 30min offset change', () {
      final next = TimeUtils.nextDstTransition(
        'Australia/Lord_Howe',
        DateTime.utc(2026, 3, 1),
      );
      expect(next, isNotNull);
      // Verify the offset change is indeed 30 minutes:
      final loc = tz.getLocation('Australia/Lord_Howe');
      final before = tz.TZDateTime.from(
        next!.subtract(const Duration(hours: 1)),
        loc,
      ).timeZone.offset;
      final after = tz.TZDateTime.from(
        next.add(const Duration(hours: 1)),
        loc,
      ).timeZone.offset;
      expect((after - before).abs(), equals(Duration(minutes: 30)));
    });

    test('transition within 7 days is detected', () {
      // One week before the October Berlin transition:
      final before = DateTime.utc(2026, 10, 18);
      final transition = TimeUtils.nextDstTransition('Europe/Berlin', before);
      expect(transition, isNotNull);
      final daysUntil = transition!.difference(before).inDays;
      expect(daysUntil, lessThanOrEqualTo(7));
      expect(daysUntil, greaterThan(0));
    });

    test('transition today has daysUntil = 0', () {
      // Same day as transition, but before it:
      final sameDay = DateTime.utc(2026, 10, 25, 0, 30);
      final transition = TimeUtils.nextDstTransition('Europe/Berlin', sameDay);
      expect(transition, isNotNull);
      final daysUntil = transition!.difference(sameDay).inDays;
      expect(daysUntil, equals(0));
    });

    test('zones without upcoming changes report none (no 2038 end marker)', () {
      for (final zone in [
        'Asia/Kathmandu',
        'Pacific/Kiritimati',
        'Asia/Colombo',
      ]) {
        expect(
          TimeUtils.nextDstTransitions(zone, DateTime.utc(2026, 10, 18)),
          isEmpty,
          reason: zone,
        );
      }
    });
  });

  group('TimeUtils.nextDstTransitions', () {
    test('nextDstTransitions returns correct count', () {
      final transitions = TimeUtils.nextDstTransitions(
        'Europe/Berlin',
        DateTime.utc(2026, 1, 1),
        count: 4,
      );
      expect(transitions.length, equals(4));
      // All transitions are in the future:
      for (final t in transitions) {
        expect(t.isAfter(DateTime.utc(2026, 1, 1)), isTrue);
      }
      // Transitions are sorted chronologically:
      for (int i = 1; i < transitions.length; i++) {
        expect(transitions[i].isAfter(transitions[i - 1]), isTrue);
      }
    });

    test('Lord Howe spring transition: LHST -> LHDT', () {
      // Lord Howe goes to summer time in October
      final transitions = TimeUtils.nextDstTransitions(
        'Australia/Lord_Howe',
        DateTime.utc(2026, 9, 1),
        count: 1,
      );
      expect(transitions, isNotEmpty);
      final result = TimeUtils.dstTransitionAbbreviations(
        'Australia/Lord_Howe',
        transitions.first,
      );
      // +10:30 -> +11:00
      expect(result.before, equals('+1030'));
      expect(result.after, equals('+11'));
    });

    test('Chatham autumn transition: NZDT -> NZST direction', () {
      // Chatham: +13:45 summer / +12:45 winter
      final transitions = TimeUtils.nextDstTransitions(
        'Pacific/Chatham',
        DateTime.utc(2026, 1, 1),
        count: 2,
      );
      expect(transitions.length, equals(2));
      // First transition in 2026 is autumn (clocks back):
      final autumnAbbrs = TimeUtils.dstTransitionAbbreviations(
        'Pacific/Chatham',
        transitions[0],
      );
      final springAbbrs = TimeUtils.dstTransitionAbbreviations(
        'Pacific/Chatham',
        transitions[1],
      );
      // Autumn: summer abbr -> winter abbr
      expect(autumnAbbrs.before, isNot(equals(autumnAbbrs.after)));
      // Spring: winter abbr -> summer abbr (reversed)
      expect(springAbbrs.before, equals(autumnAbbrs.after));
      expect(springAbbrs.after, equals(autumnAbbrs.before));
    });

    test('UTC has no transitions', () {
      final transitions = TimeUtils.nextDstTransitions(
        'UTC',
        DateTime.utc(2026, 1, 1),
      );
      expect(transitions, isEmpty);
    });
  });

  group('TimeUtils.dstTransitionAbbreviations', () {
    test('Berlin autumn transition 2026: CEST -> CET', () {
      // 2026-10-25 01:00 UTC: clocks go back from 03:00 CEST to 02:00 CET
      final transition = DateTime.utc(2026, 10, 25, 1, 0, 0);
      final result = TimeUtils.dstTransitionAbbreviations(
        'Europe/Berlin',
        transition,
      );
      expect(result.before, equals('CEST'));
      expect(result.after, equals('CET'));
    });

    test('Berlin spring transition 2027: CET -> CEST', () {
      final transition = DateTime.utc(2027, 3, 28, 1, 0, 0);
      final result = TimeUtils.dstTransitionAbbreviations(
        'Europe/Berlin',
        transition,
      );
      expect(result.before, equals('CET'));
      expect(result.after, equals('CEST'));
    });

    test(
      'nextDstTransition (singular) matches first of nextDstTransitions',
      () {
        final afterUtc = DateTime.utc(2026, 6, 1);
        final single = TimeUtils.nextDstTransition('Europe/Berlin', afterUtc);
        final list = TimeUtils.nextDstTransitions(
          'Europe/Berlin',
          afterUtc,
          count: 1,
        );
        expect(single, equals(list.firstOrNull));
      },
    );
  });

  group('TimeUtils.wallClockAroundTransition', () {
    test('Berlin autumn: 03:00 CEST becomes 02:00 CET (the hour repeats)', () {
      final wall = TimeUtils.wallClockAroundTransition(
        'Europe/Berlin',
        DateTime.utc(2026, 10, 25, 1),
      );
      expect(wall.before, equals(DateTime.utc(2026, 10, 25, 3)));
      expect(wall.after, equals(DateTime.utc(2026, 10, 25, 2)));
      expect(wall.offsetBefore, const Duration(hours: 2));
      expect(wall.offsetAfter, const Duration(hours: 1));
    });

    test(
      'Berlin spring: 02:00 CET becomes 03:00 CEST (the hour is skipped)',
      () {
        final wall = TimeUtils.wallClockAroundTransition(
          'Europe/Berlin',
          DateTime.utc(2027, 3, 28, 1),
        );
        expect(wall.before, equals(DateTime.utc(2027, 3, 28, 2)));
        expect(wall.after, equals(DateTime.utc(2027, 3, 28, 3)));
        expect(wall.offsetBefore, const Duration(hours: 1));
        expect(wall.offsetAfter, const Duration(hours: 2));
      },
    );

    test('Lord Howe: 30-minute change', () {
      final wall = TimeUtils.wallClockAroundTransition(
        'Australia/Lord_Howe',
        DateTime.utc(2026, 10, 3, 15, 30),
      );
      expect(wall.before, equals(DateTime.utc(2026, 10, 4, 2, 0)));
      expect(wall.after, equals(DateTime.utc(2026, 10, 4, 2, 30)));
      expect(wall.offsetBefore, const Duration(hours: 10, minutes: 30));
      expect(wall.offsetAfter, const Duration(hours: 11));
    });
  });

  group('TimeUtils.dayProgressInZone', () {
    test('a normal day has 86,400 seconds', () {
      final progress = TimeUtils.dayProgressInZone(
        DateTime.utc(2026, 6, 15, 12),
        'Europe/Berlin',
      ); // 14:00 CEST
      expect(progress, (elapsedSeconds: 50400, dayLengthSeconds: 86400));
    });

    test(
      'autumn: 25-hour day, the count continues through the repeated hour',
      () {
        expect(
          TimeUtils.dayProgressInZone(
            DateTime.utc(2026, 10, 25, 0, 59, 59),
            'Europe/Berlin',
          ),
          (elapsedSeconds: 10799, dayLengthSeconds: 90000),
        ); // 02:59:59 CEST
        expect(
          TimeUtils.dayProgressInZone(
            DateTime.utc(2026, 10, 25, 1),
            'Europe/Berlin',
          ),
          (elapsedSeconds: 10800, dayLengthSeconds: 90000),
        ); // 02:00:00 CET
        expect(
          TimeUtils.dayProgressInZone(
            DateTime.utc(2026, 10, 25, 22, 59, 59),
            'Europe/Berlin',
          ).elapsedSeconds,
          89999,
        ); // 23:59:59 CET
      },
    );

    test('spring: 23-hour day', () {
      expect(
        TimeUtils.dayProgressInZone(
          DateTime.utc(2027, 3, 28, 1),
          'Europe/Berlin',
        ),
        (elapsedSeconds: 7200, dayLengthSeconds: 82800),
      ); // 03:00:00 CEST
    });

    test('skipped midnight: the day starts at the transition', () {
      // São Paulo, 2018-11-04: 00:00 BRT became 01:00 BRST.
      expect(
        TimeUtils.dayProgressInZone(
          DateTime.utc(2018, 11, 4, 3),
          'America/Sao_Paulo',
        ),
        (elapsedSeconds: 0, dayLengthSeconds: 82800),
      );
    });

    test('unknown zone falls back to UTC', () {
      expect(
        TimeUtils.dayProgressInZone(
          DateTime.utc(2026, 6, 15, 12),
          'Nowhere/Land',
        ).dayLengthSeconds,
        86400,
      );
    });
  });

  group('TimeUtils: remaining time of the day', () {
    const start = (elapsedSeconds: 0, dayLengthSeconds: 86400);
    const noon = (elapsedSeconds: 43200, dayLengthSeconds: 86400);
    const lastSecond = (elapsedSeconds: 86399, dayLengthSeconds: 86400);
    const lastSecondOf25HourDay = (
      elapsedSeconds: 89999,
      dayLengthSeconds: 90000,
    );

    test('seconds: the day length at the start, 1 in the last second', () {
      expect(TimeUtils.remainingSeconds(start), 86400);
      expect(TimeUtils.remainingSeconds(lastSecond), 1);
      expect(TimeUtils.remainingSeconds(lastSecondOf25HourDay), 1);
    });

    test('day minute, day percent', () {
      expect(TimeUtils.dayMinuteRemaining(noon), (minutes: 720, seconds: 0));
      expect(TimeUtils.dayMinuteRemaining(start), (minutes: 1440, seconds: 0));
      expect(TimeUtils.dayPercentRemaining(noon), 50.0);
      expect(TimeUtils.dayPercentRemaining(start), 100.0);
    });

    test('decimal time adds up to 10 hours with the elapsed time', () {
      expect(TimeUtils.decimalTimeRemaining(start), (
        hours: 10,
        minutes: 0,
        seconds: 0,
      ));
      expect(TimeUtils.decimalTimeRemaining(noon), (
        hours: 5,
        minutes: 0,
        seconds: 0,
      ));
      expect(TimeUtils.decimalTimeRemaining(lastSecond), (
        hours: 0,
        minutes: 0,
        seconds: 1,
      ));
    });

    test('Swatch beats and New Earth Time', () {
      expect(
        TimeUtils.swatchBeatsRemaining(DateTime.utc(2026, 1, 1, 23)),
        closeTo(1000, 1e-9),
      );
      expect(
        TimeUtils.newEarthTimeDegreesRemaining(DateTime.utc(2026, 1, 1, 12)),
        closeTo(180, 1e-9),
      );
    });
  });

  // Inverse functions

  group('TimeUtils: inverse functions', () {
    final moments = [
      DateTime.utc(1972, 1, 1),
      DateTime.utc(1981, 7, 1),
      DateTime.utc(2016, 12, 31, 23, 59, 59),
      DateTime.utc(2017, 1, 1),
      DateTime.utc(2026, 11, 28, 14, 5, 9),
    ];

    test('Unix, TAI and GPS time are reversed exactly', () {
      for (final moment in moments) {
        expect(
          TimeUtils.fromUnixTimestamp(TimeUtils.unixTimestamp(moment)),
          moment,
        );
        expect(
          TimeUtils.fromTaiUnixTimestamp(TimeUtils.taiUnixTimestamp(moment)),
          moment,
          reason: 'TAI $moment',
        );
        expect(
          TimeUtils.fromGpsTime(TimeUtils.gpsTime(moment)),
          moment,
          reason: 'GPS $moment',
        );
      }
    });

    test('the TAI value of a leap second continues at the next midnight', () {
      final newYear = DateTime.utc(2017, 1, 1);
      final taiAtNewYear = TimeUtils.taiUnixTimestamp(newYear);
      expect(
        TimeUtils.fromTaiUnixTimestamp(taiAtNewYear - 2),
        DateTime.utc(2016, 12, 31, 23, 59, 59),
      );
      expect(TimeUtils.fromTaiUnixTimestamp(taiAtNewYear - 1), newYear); // :60
      expect(TimeUtils.fromTaiUnixTimestamp(taiAtNewYear), newYear);
    });

    test('Julian dates are reversed to the second', () {
      for (final moment in moments) {
        expect(TimeUtils.fromJulianDate(TimeUtils.julianDate(moment)), moment);
        expect(
          TimeUtils.fromModifiedJulianDate(
            TimeUtils.modifiedJulianDate(moment),
          ),
          moment,
        );
        expect(
          TimeUtils.fromModifiedJulianDate2000(
            TimeUtils.modifiedJulianDate2000(moment),
          ),
          moment,
        );
      }
    });
  });
}
