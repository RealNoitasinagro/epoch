import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../app/layout_constants.dart';
import '../../time/fuzzy_time.dart';
import 'dial_painting.dart';

/// The fuzzy clock has no minute level: it is covered by the analog clocks.
const kMaxFuzzyClockLevel = FuzzyTimeLevel.fiveMinutes;

FuzzyTimeLevel clampToFuzzyClockLevel(FuzzyTimeLevel level) =>
    level.index > kMaxFuzzyClockLevel.index ? kMaxFuzzyClockLevel : level;

// ── Geometry (hours on the 24-hour dial, angles in radians) ─────────────────

/// Angle of an hour on the 24-hour dial: 00 at the top, 12 at the bottom.
double fuzzyDayDialAngle(double hour) => hour / 24 * kFullCircle;

/// The span of the day a cell of levels 1 to 3 stands for, as hours on the
/// 24-hour dial; [end] may exceed 24 where the span crosses midnight. Null
/// for the clock levels.
({double start, double end})? fuzzyClockHours(FuzzyCell cell) => switch (cell) {
  DayOrNightCell(:final value) =>
    value == DayOrNight.day ? (start: 6, end: 22) : (start: 22, end: 30),
  DayPartCell(:final value) => switch (value) {
    CoarseDayPart.night => (start: 22, end: 29),
    CoarseDayPart.morning => (start: 5, end: 9),
    CoarseDayPart.lateMorning => (start: 9, end: 11),
    CoarseDayPart.noon => (start: 11, end: 14),
    CoarseDayPart.afternoon => (start: 14, end: 18),
    CoarseDayPart.evening => (start: 18, end: 22),
  },
  EarlyOrLateCell(:final value) => switch (value) {
    FuzzyDayPart.night => (start: 22, end: 26),
    FuzzyDayPart.deepNight => (start: 2, end: 5),
    FuzzyDayPart.earlyMorning => (start: 5, end: 7),
    FuzzyDayPart.morning => (start: 7, end: 9),
    FuzzyDayPart.lateMorning => (start: 9, end: 11),
    FuzzyDayPart.noon => (start: 11, end: 14),
    FuzzyDayPart.earlyAfternoon => (start: 14, end: 16),
    FuzzyDayPart.lateAfternoon => (start: 16, end: 18),
    FuzzyDayPart.earlyEvening => (start: 18, end: 20),
    FuzzyDayPart.evening => (start: 20, end: 22),
  },
  ClockTimeCell() => null,
};

/// The hour hand points at the cell, not at the exact time.
double fuzzyClockHandAngle(ClockCell cell) =>
    (cell.hour % 12 + cell.minute / 60) / 12 * kFullCircle;

/// The arc of the minute cell on the 12-hour dial, centered on the minutes.
({double start, double sweep}) fuzzyClockMinuteArc(
  ClockCell cell,
  FuzzyTimeLevel level,
) {
  final halfCell = (fuzzyStepMinutes(level) ?? 5) / 2 / 60 * kFullCircle;
  return (
    start: cell.minute / 60 * kFullCircle - halfCell,
    sweep: halfCell * 2,
  );
}

// ── Layout (fractions of the dial radius) ───────────────────────────────────

/// Filled sectors stop inside the ring of numbers, so no number is covered.
const double kFuzzySectorRadius = 0.62;
const double _dayTickOuter = 0.955;
const double _dayTickLength = 0.06;
const double _dayLabelRadius = 0.76;
const double _dayLabelFontSize = 0.10;

const double _arcRadius = 0.90;
const double _arcWidth = 0.10;
const double _hourTickOuter = 0.82;
const double _hourTickLength = 0.06;
const double _hourLabelRadius = 0.62;
const double _hourLabelFontSize = 0.13;
const double _handLength = 0.48;
const double _handWidth = 0.075;
const double _centerRingRadius = 0.05;
const double _tickWidth = 0.012;

/// A clock that shows the fuzziness of its level: levels 1 to 3 fill a
/// sector of a 24-hour dial, levels 4 and 5 point an hour hand at the cell
/// and mark the minute cell with an arc.
class FuzzyClock extends StatelessWidget {
  /// Wall-clock reading of the zone.
  final DateTime now;
  final FuzzyTimeLevel level;
  final Color color;
  final double diameter;

  const FuzzyClock({
    super.key,
    required this.now,
    required this.level,
    this.color = Colors.white,
    this.diameter = kGraphicalAnalogClockDiameterDefault,
  });

  @override
  Widget build(BuildContext context) {
    final clockLevel = clampToFuzzyClockLevel(level);
    return CustomPaint(
      size: Size.square(diameter),
      painter: _FuzzyClockPainter(
        cell: quantizeFuzzyTime(now, clockLevel),
        level: clockLevel,
        color: color,
      ),
    );
  }
}

class _FuzzyClockPainter extends CustomPainter {
  final FuzzyCell cell;
  final FuzzyTimeLevel level;
  final Color color;

  const _FuzzyClockPainter({
    required this.cell,
    required this.level,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.shortestSide / 2;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    paintDialRim(canvas, radius, color);
    if (cell case ClockTimeCell(:final value)) {
      _paintTwelveHourDial(canvas, radius, value);
    } else {
      _paintDayDial(canvas, radius);
    }
    canvas.restore();
  }

  TextStyle _labelStyle(double radius, double fontSize) => TextStyle(
    color: color,
    fontSize: radius * fontSize,
    fontWeight: FontWeight.w500,
  );

  void _paintDayDial(Canvas canvas, double radius) {
    final hours = fuzzyClockHours(cell);
    if (hours != null) {
      canvas.drawArc(
        Rect.fromCircle(
          center: Offset.zero,
          radius: radius * kFuzzySectorRadius,
        ),
        fuzzyDayDialAngle(hours.start) - math.pi / 2,
        fuzzyDayDialAngle(hours.end - hours.start),
        true,
        Paint()
          ..color = color
          ..isAntiAlias = true,
      );
    }
    final tickPaint = dialStrokePaint(color, radius * _tickWidth);
    for (var hour = 0; hour < 24; hour++) {
      final angle = fuzzyDayDialAngle(hour.toDouble());
      paintDialTick(
        canvas,
        radius,
        angle,
        _dayTickOuter,
        _dayTickLength,
        tickPaint,
      );
      if (hour.isEven) {
        paintDialText(
          canvas,
          hour.toString().padLeft(2, '0'),
          dialPointAt(angle, radius * _dayLabelRadius),
          _labelStyle(radius, _dayLabelFontSize),
        );
      }
    }
  }

  void _paintTwelveHourDial(Canvas canvas, double radius, ClockCell clockCell) {
    final arc = fuzzyClockMinuteArc(clockCell, level);
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: radius * _arcRadius),
      arc.start - math.pi / 2,
      arc.sweep,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * _arcWidth
        ..isAntiAlias = true,
    );
    final tickPaint = dialStrokePaint(color, radius * _tickWidth);
    for (var hour = 1; hour <= 12; hour++) {
      final angle = hour / 12 * kFullCircle;
      paintDialTick(
        canvas,
        radius,
        angle,
        _hourTickOuter,
        _hourTickLength,
        tickPaint,
      );
      paintDialText(
        canvas,
        hour.toString(),
        dialPointAt(angle, radius * _hourLabelRadius),
        _labelStyle(radius, _hourLabelFontSize),
      );
    }
    final length = radius * _handLength;
    final width = radius * _handWidth;
    paintDialHand(
      canvas,
      radius,
      color,
      fuzzyClockHandAngle(clockCell),
      outline: dialHandOutline(length, width),
      cutout: dialHandCutout(length, width),
      centerHoleRadius: radius * _centerRingRadius,
    );
    canvas.drawCircle(
      Offset.zero,
      radius * _centerRingRadius,
      dialStrokePaint(color, radius * 0.018),
    );
  }

  @override
  bool shouldRepaint(_FuzzyClockPainter old) =>
      old.cell != cell || old.level != level || old.color != color;
}
