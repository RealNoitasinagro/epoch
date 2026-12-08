import 'package:epoch/models/time_value.dart';
import 'package:epoch/time/time_shift_input.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('evaluateTimeShiftInput', () {
    final now = DateTime.utc(2026, 11, 28, 14, 5, 9);

    test('empty, nonsense and out of range', () {
      expect(
        evaluateTimeShiftInput(' ', null, now).status,
        TimeShiftInputStatus.empty,
      );
      expect(
        evaluateTimeShiftInput('abc', null, now).status,
        TimeShiftInputStatus.notANumber,
      );
      expect(
        evaluateTimeShiftInput('5e9', null, now).status,
        TimeShiftInputStatus.notANumber,
      );
      expect(
        evaluateTimeShiftInput('5000000000', null, now).status,
        TimeShiftInputStatus.outOfRange,
      );
    });

    test('an ambiguous number needs a scale, then it is understood', () {
      expect(
        evaluateTimeShiftInput('1800000000', null, now).status,
        TimeShiftInputStatus.needsScale,
      );
      final chosen = evaluateTimeShiftInput(
        '1800000000',
        ValueType.unixSeconds,
        now,
      );
      expect(chosen.status, TimeShiftInputStatus.differsFromChips);
      expect(chosen.moment, DateTime.utc(2027, 1, 15, 8));
    });

    test('a scale that does not fit the number is out of range', () {
      expect(
        evaluateTimeShiftInput('2461000.5', ValueType.unixSeconds, now).status,
        TimeShiftInputStatus.outOfRange,
      );
    });

    test(
      'an unambiguous Julian date picks its scale and matches once the chips follow',
      () {
        final first = evaluateTimeShiftInput('2461000.5', null, now);
        expect(first.scale, ValueType.julianDate);
        expect(
          evaluateTimeShiftInput('2461000.5', null, first.moment!).status,
          TimeShiftInputStatus.ok,
        );
      },
    );
  });

  group('parseTimeShiftNumber', () {
    test('plain integers and decimals, either decimal separator', () {
      expect(parseTimeShiftNumber('1800000000'), 1800000000);
      expect(parseTimeShiftNumber('2461000.25'), 2461000.25);
      expect(parseTimeShiftNumber('2461000,25'), 2461000.25);
    });

    test('thousands separators in either language', () {
      expect(parseTimeShiftNumber('1,800,000,000'), 1800000000);
      expect(parseTimeShiftNumber('1.800.000.000'), 1800000000);
      expect(parseTimeShiftNumber('1 800 000 000'), 1800000000);
      expect(parseTimeShiftNumber('1,234'), 1234);
    });

    test('thousands and decimals together', () {
      expect(parseTimeShiftNumber('2,461,000.25'), 2461000.25);
      expect(parseTimeShiftNumber('2.461.000,25'), 2461000.25);
    });

    test('a single separator with two digits behind it is decimal', () {
      expect(parseTimeShiftNumber('12,34'), 12.34);
    });

    test('nonsense is rejected', () {
      for (final text in [
        '',
        'abc',
        '12abc',
        '1..2',
        '1,2,3',
        '--5',
        '1e9',
        '5.',
        '1.234,567.5',
        '.5',
      ]) {
        expect(parseTimeShiftNumber(text), isNull, reason: text);
      }
    });
  });

  group('momentOfValue', () {
    test('Unix time', () {
      expect(
        momentOfValue(ValueType.unixSeconds, 1000000000),
        DateTime.utc(2001, 9, 9, 1, 46, 40),
      );
    });

    test('the supported range is enforced', () {
      expect(momentOfValue(ValueType.unixSeconds, -1), isNull);
      expect(momentOfValue(ValueType.unixSeconds, 2200000000), isNull);
      expect(momentOfValue(ValueType.julianDate, 2400000), isNull);
    });
  });

  group('candidateScales: what the user still has to decide', () {
    test('a fraction rules out the scales that count whole seconds', () {
      expect(candidateScales(2461000.5), [ValueType.julianDate]);
      expect(candidateScales(1800000000.5), isEmpty);
    });

    test('ten digits: seconds on Unix, TAI or GPS', () {
      expect(candidateScales(1800000000), [
        ValueType.unixSeconds,
        ValueType.tai,
        ValueType.gps,
      ]);
    });

    test('61000: seconds, or days as reduced or modified Julian date', () {
      expect(candidateScales(61000), [
        ValueType.unixSeconds,
        ValueType.tai,
        ValueType.gps,
        ValueType.reducedJulianDate,
        ValueType.modifiedJulianDate,
      ]);
    });

    test('42: seconds, or days of MJD2000', () {
      expect(candidateScales(42), [
        ValueType.unixSeconds,
        ValueType.tai,
        ValueType.gps,
        ValueType.modifiedJulianDate2000,
      ]);
    });

    test('numbers that are a moment on no scale', () {
      expect(candidateScales(5e9), isEmpty);
      expect(candidateScales(1e300), isEmpty);
      expect(candidateScales(double.nan), isEmpty);
    });
  });

  group('TimeShiftInputFormatter', () {
    TextEditingValue run(String text) => TimeShiftInputFormatter()
        .formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: text));

    test('a pasted label and its colon are dropped', () {
      expect(run('GPS time (s): 1,480,578,911').text, '1,480,578,911');
    });

    test('no whitespace is left over', () {
      expect(run('Decimal time (local) – remaining: 6ʰ21ᵐ96ˢ').text, '62196');
    });

    test('a plain number is untouched', () {
      expect(run('1800000000').text, '1800000000');
    });
  });

  test('valueOfMoment reverses momentOfValue for every scale', () {
    final moment = DateTime.utc(2026, 11, 28, 14, 5, 9);
    for (final type in timeShiftInputTypes) {
      final value = valueOfMoment(type, moment)!;
      expect(momentOfValue(type, value), moment, reason: type.name);
    }
  });

  test('formatTimeShiftValue is read back by the parser', () {
    final moment = DateTime.utc(2026, 11, 28, 14, 5, 9);
    for (final type in timeShiftInputTypes) {
      final text = formatTimeShiftValue(type, valueOfMoment(type, moment)!);
      expect(
        momentOfValue(type, parseTimeShiftNumber(text)!),
        moment,
        reason: type.name,
      );
    }
  });

  test('every input scale has a range with the first before the last', () {
    final ranges = timeShiftInputRanges();
    expect(ranges.map((range) => range.type), timeShiftInputTypes);
    for (final range in ranges) {
      expect(
        double.parse(range.first),
        lessThan(double.parse(range.last)),
        reason: range.type.name,
      );
    }
  });
}
