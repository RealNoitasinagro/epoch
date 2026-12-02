import 'dart:math' as math;
import 'package:epoch/time/fuzzy_time.dart';
import 'package:epoch/widgets/clocks/dial_painting.dart';
import 'package:epoch/widgets/clocks/fuzzy_clock.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DateTime at(int hour, [int minute = 0]) => DateTime(2026, 1, 1, hour, minute);

  group('fuzzyClockHours', () {
    test(
      'every hour lies in the span of its cell, on every day-part level',
      () {
        for (final level in [
          FuzzyTimeLevel.dayOrNight,
          FuzzyTimeLevel.partOfDay,
          FuzzyTimeLevel.earlyOrLate,
        ]) {
          for (var hour = 0; hour < 24; hour++) {
            final span = fuzzyClockHours(quantizeFuzzyTime(at(hour), level))!;
            final offset = ((hour + 0.5) - span.start) % 24;
            expect(
              offset,
              lessThan(span.end - span.start),
              reason: '$level $hour',
            );
          }
        }
      },
    );

    test('the night crosses midnight', () {
      final night = fuzzyClockHours(
        quantizeFuzzyTime(at(23), FuzzyTimeLevel.dayOrNight),
      )!;
      expect((night.start, night.end), (22, 30));
    });

    test('the clock levels have no sector', () {
      expect(
        fuzzyClockHours(quantizeFuzzyTime(at(12), FuzzyTimeLevel.fiveMinutes)),
        isNull,
      );
    });
  });

  group('hour hand and minute arc', () {
    test('the hand points at the cell, not at the exact time', () {
      final cell =
          (quantizeFuzzyTime(at(14, 27), FuzzyTimeLevel.fiveMinutes)
                  as ClockTimeCell)
              .value;
      expect(
        fuzzyClockHandAngle(cell),
        closeTo((2 + 25 / 60) / 12 * 2 * math.pi, 1e-9),
      );
    });

    test('rounding into the next hour moves the hand to it', () {
      final cell =
          (quantizeFuzzyTime(at(12, 58), FuzzyTimeLevel.fiveMinutes)
                  as ClockTimeCell)
              .value;
      expect(fuzzyClockHandAngle(cell), closeTo(math.pi / 6, 1e-9));
    });

    test('the arc is centered on the minutes, 30° wide for five minutes', () {
      final arc = fuzzyClockMinuteArc((
        hour: 2,
        minute: 25,
      ), FuzzyTimeLevel.fiveMinutes);
      expect(arc.sweep, closeTo(math.pi / 6, 1e-9));
      expect(arc.start + arc.sweep / 2, closeTo(25 / 60 * kFullCircle, 1e-9));
    });

    test('a quarter-hour cell is 90° wide', () {
      final arc = fuzzyClockMinuteArc((
        hour: 2,
        minute: 15,
      ), FuzzyTimeLevel.quarterHour);
      expect(arc.sweep, closeTo(math.pi / 2, 1e-9));
    });
  });

  test('the minute level is clamped for the clock', () {
    expect(
      clampToFuzzyClockLevel(FuzzyTimeLevel.minute),
      FuzzyTimeLevel.fiveMinutes,
    );
    expect(
      clampToFuzzyClockLevel(FuzzyTimeLevel.partOfDay),
      FuzzyTimeLevel.partOfDay,
    );
  });
}
