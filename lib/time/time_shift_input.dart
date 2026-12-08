import 'package:flutter/services.dart';
import '../models/time_value.dart';
import 'effective_clock.dart';
import 'time_utils.dart';

/// The value types a moment can be entered as in Time Shift.
const timeShiftInputTypes = [
  ValueType.unixSeconds,
  ValueType.tai,
  ValueType.gps,
  ValueType.julianDate,
  ValueType.reducedJulianDate,
  ValueType.modifiedJulianDate,
  ValueType.dublinJulianDate,
  ValueType.cnesJulianDate,
  ValueType.ccsdsJulianDate,
  ValueType.modifiedJulianDate2000,
];

/// The scales that count whole seconds; a fraction cannot be entered there.
const _wholeSecondTypes = {ValueType.unixSeconds, ValueType.tai, ValueType.gps};

/// Beyond this size no scale yields a moment; also guards the arithmetic.
const _maxPlausibleNumber = 1e11;

/// Longest text the input field accepts.
const kTimeShiftInputMaxLength = 20;

enum TimeShiftInputStatus {
  empty, // nothing entered: the chips decide
  notANumber,
  outOfRange, // a number, but a moment on no scale (or not on the chosen one)
  needsScale, // several scales fit, none chosen
  differsFromChips, // understood, but the chips show another moment
  ok,
}

typedef TimeShiftInput = ({
  TimeShiftInputStatus status,
  ValueType? scale, // chosen or the only candidate
  DateTime? moment, // set where the scale is known
});

TimeShiftInput evaluateTimeShiftInput(
  String text,
  ValueType? chosenScale,
  DateTime displayedInstant,
) {
  if (text.trim().isEmpty) {
    return (status: TimeShiftInputStatus.empty, scale: null, moment: null);
  }
  final number = parseTimeShiftNumber(text);
  if (number == null) {
    return (status: TimeShiftInputStatus.notANumber, scale: null, moment: null);
  }
  final candidates = candidateScales(number);
  final scale =
      chosenScale ?? (candidates.length == 1 ? candidates.single : null);
  if (candidates.isEmpty || (scale != null && !candidates.contains(scale))) {
    return (status: TimeShiftInputStatus.outOfRange, scale: null, moment: null);
  }
  if (scale == null) {
    return (status: TimeShiftInputStatus.needsScale, scale: null, moment: null);
  }
  final moment = momentOfValue(scale, number)!;
  return (
    status: moment == displayedInstant
        ? TimeShiftInputStatus.ok
        : TimeShiftInputStatus.differsFromChips,
    scale: scale,
    moment: moment,
  );
}

/// Parses a number written in any usual way ("1,800,000,000", "1.800.000.000",
/// "2461000.25", "2461000,25"); null if it is not a number. A single
/// separator followed by exactly three digits is a thousands separator,
/// otherwise the last separator is the decimal one.
double? parseTimeShiftNumber(String text) {
  final compact = text.replaceAll(RegExp(r"[\s\u00a0\u202f']"), '');
  final separators = RegExp(
    r'[.,]',
  ).allMatches(compact).map((match) => match.start).toList();
  final kinds = {for (final position in separators) compact[position]};

  // The decimal mark, if there is one: the last of two different separators,
  // or a single separator that is not followed by exactly three digits.
  String? decimalMark;
  if (kinds.length > 1) {
    decimalMark = compact[separators.last];
  } else if (separators.length == 1 &&
      compact.length - separators.first - 1 != 3) {
    decimalMark = compact[separators.first];
  }

  var integerPart = compact;
  var fraction = '';
  if (decimalMark != null) {
    final markPosition = compact.lastIndexOf(decimalMark);
    integerPart = compact.substring(0, markPosition);
    fraction = compact.substring(markPosition + 1);
    if (!RegExp(r'^\d+$').hasMatch(fraction)) return null;
  }

  // Digits, or digits in groups of three with one kind of separator.
  final isPlain = RegExp(r'^[+-]?\d+$').hasMatch(integerPart);
  final isGrouped = RegExp(
    r'^[+-]?\d{1,3}([.,])\d{3}(\1\d{3})*$',
  ).hasMatch(integerPart);
  if (!isPlain && !isGrouped) return null;

  final digits = integerPart.replaceAll(RegExp(r'[.,]'), '');
  return double.tryParse(fraction.isEmpty ? digits : '$digits.$fraction');
}

DateTime? momentOfValue(ValueType type, double number) {
  if (!number.isFinite || number.abs() > _maxPlausibleNumber) return null;
  if (_wholeSecondTypes.contains(type) && number != number.roundToDouble()) {
    return null;
  }
  try {
    final moment = switch (type) {
      ValueType.unixSeconds => TimeUtils.fromUnixTimestamp(number.round()),
      ValueType.tai => TimeUtils.fromTaiUnixTimestamp(number.round()),
      ValueType.gps => TimeUtils.fromGpsTime(number.round()),
      ValueType.julianDate => TimeUtils.fromJulianDate(number),
      ValueType.reducedJulianDate => TimeUtils.fromReducedJulianDate(number),
      ValueType.modifiedJulianDate => TimeUtils.fromModifiedJulianDate(number),
      ValueType.dublinJulianDate => TimeUtils.fromDublinJulianDate(number),
      ValueType.cnesJulianDate => TimeUtils.fromCnesJulianDate(number),
      ValueType.ccsdsJulianDate => TimeUtils.fromCcsdsJulianDate(number),
      ValueType.modifiedJulianDate2000 => TimeUtils.fromModifiedJulianDate2000(
        number,
      ),
      _ => null,
    };
    return moment != null && EffectiveClock.isSupported(moment) ? moment : null;
  } on ArgumentError {
    // Too far from the epoch for DateTime (RangeError is an ArgumentError):
    // not a moment on this scale.
    return null;
  }
}

/// The scales on which [number] is a moment in the supported range.
List<ValueType> candidateScales(double number) => [
  for (final type in timeShiftInputTypes)
    if (momentOfValue(type, number) != null) type,
];

/// The reverse direction, for showing a chosen moment on a scale.
double? valueOfMoment(ValueType type, DateTime utc) => switch (type) {
  ValueType.unixSeconds => TimeUtils.unixTimestamp(utc).toDouble(),
  ValueType.tai => TimeUtils.taiUnixTimestamp(utc).toDouble(),
  ValueType.gps => TimeUtils.gpsTime(utc).toDouble(),
  ValueType.julianDate => TimeUtils.julianDate(utc),
  ValueType.reducedJulianDate => TimeUtils.reducedJulianDate(utc),
  ValueType.modifiedJulianDate => TimeUtils.modifiedJulianDate(utc),
  ValueType.dublinJulianDate => TimeUtils.dublinJulianDate(utc),
  ValueType.cnesJulianDate => TimeUtils.cnesJulianDate(utc),
  ValueType.ccsdsJulianDate => TimeUtils.ccsdsJulianDate(utc),
  ValueType.modifiedJulianDate2000 => TimeUtils.modifiedJulianDate2000(utc),
  _ => null,
};

/// A value as the input field shows it: plain, with a dot as decimal mark.
String formatTimeShiftValue(ValueType type, double value) =>
    _wholeSecondTypes.contains(type)
    ? value.round().toString()
    : value.toStringAsFixed(julianDatePrecision);

/// The range of values on each scale that fall into the supported period.
List<({ValueType type, String first, String last})> timeShiftInputRanges() => [
  for (final type in timeShiftInputTypes)
    (
      type: type,
      first: formatTimeShiftValue(
        type,
        valueOfMoment(type, EffectiveClock.earliestMoment)!,
      ),
      last: formatTimeShiftValue(
        type,
        valueOfMoment(type, EffectiveClock.latestMoment)!,
      ),
    ),
];

/// Pasted values may come with their label ("GPS time (s): 1,480,578,911"):
/// everything up to the last colon goes, then only characters of a number stay.
class TimeShiftInputFormatter extends TextInputFormatter {
  static final _allowed = RegExp(r"[0-9.,+\- '\u00a0\u202f]");

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var text = newValue.text;
    final colon = text.lastIndexOf(':');
    if (colon >= 0) text = text.substring(colon + 1);
    text = text.split('').where(_allowed.hasMatch).join().trim();
    if (text == newValue.text) return newValue;
    if (text.length > kTimeShiftInputMaxLength) return oldValue;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
