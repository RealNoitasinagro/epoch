import 'package:flutter/material.dart';
import '../../app/layout_constants.dart';
import '../../l10n/app_localizations.dart';
import '../../time/time_utils.dart';
import 'dial_painting.dart';

const double _rowPadding = 3;
const double _dotBorderWidth = 1.5;
const double _unitGapInDots = 0.75; // between hours, minutes, seconds
const double _digitGapInDots = 0.25; // tens to units (BCD)
const double _labelBand = 16;
const double _labelGap = 6;
const int _columnsClockRows = 6; // minutes and seconds need 6 bits
const int _bcdClockRows = 4; // a decimal digit needs 4 bits

/// One column of dots: the bits (top first), the empty rows above them and
/// the gap to the column on its left.
typedef _Column = ({String bits, int firstRow, double gapBefore});

/// A label centered over [columnCount] columns.
typedef _Label = ({String text, int firstColumn, int columnCount});

/// Columns of lit and unlit dots; the drawing of both binary clocks.
class BinaryDotsPainter extends CustomPainter {
  final List<_Column> _columns;
  final List<_Label> _labels;
  final int _rowCount;
  final double dotSize;
  final Color litColor;
  final Color dimColor;
  final TextStyle labelStyle;

  BinaryDotsPainter._({
    required List<_Column> columns,
    required List<_Label> labels,
    required int rowCount,
    required this.dotSize,
    required this.litColor,
    required this.dimColor,
    required this.labelStyle,
  }) : _columns = columns,
       _labels = labels,
       _rowCount = rowCount;

  double get _topBand => _labels.isEmpty ? _labelGap : _labelBand + _labelGap;
  double get _rowPitch => dotSize + 2 * _rowPadding;

  List<double> get _columnLefts {
    var left = 0.0;
    return [
      for (final column in _columns)
        (() {
          left += column.gapBefore;
          final columnLeft = left;
          left += dotSize;
          return columnLeft;
        })(),
    ];
  }

  /// The size the drawing needs.
  Size get size =>
      Size(_columnLefts.last + dotSize, _topBand + _rowCount * _rowPitch);

  @override
  void paint(Canvas canvas, Size size) {
    final lefts = _columnLefts;
    for (var index = 0; index < _columns.length; index++) {
      final column = _columns[index];
      for (var bit = 0; bit < column.bits.length; bit++) {
        final center = Offset(
          lefts[index] + dotSize / 2,
          _topBand + (column.firstRow + bit) * _rowPitch + _rowPitch / 2,
        );
        final isLit = column.bits[bit] == '1';
        canvas.drawCircle(
          center,
          dotSize / 2,
          Paint()
            ..color = isLit ? litColor : dimColor.withAlpha(kAlphaDisabled)
            ..isAntiAlias = true,
        );
        canvas.drawCircle(
          center,
          (dotSize - _dotBorderWidth) / 2,
          Paint()
            ..color = isLit ? litColor : dimColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = _dotBorderWidth
            ..isAntiAlias = true,
        );
      }
    }
    for (final label in _labels) {
      final left = lefts[label.firstColumn];
      final right = lefts[label.firstColumn + label.columnCount - 1] + dotSize;
      paintDialText(
        canvas,
        label.text,
        Offset((left + right) / 2, _labelBand / 2),
        labelStyle,
      );
    }
  }

  @override
  bool shouldRepaint(BinaryDotsPainter old) => true; // cheap to draw
}

typedef BinaryClockDrawing = ({BinaryDotsPainter painter, Size size});

BinaryClockDrawing _drawing(BinaryDotsPainter painter) =>
    (painter: painter, size: painter.size);

/// Hours, minutes and seconds as one binary number each. Labels are drawn
/// if [l10n] is given.
BinaryClockDrawing binaryColumnsDrawing({
  required DateTime wallClock,
  required bool showSeconds,
  required double dotSize,
  required Color litColor,
  required Color dimColor,
  AppLocalizations? l10n,
  TextStyle labelStyle = const TextStyle(),
}) {
  final bin = TimeUtils.binaryTime(wallClock);
  final numbers = [bin.hours, bin.minutes, if (showSeconds) bin.seconds];
  final labelTexts = [
    l10n?.labelHours,
    l10n?.labelMinutes,
    if (showSeconds) l10n?.labelSeconds,
  ];
  return _drawing(
    BinaryDotsPainter._(
      columns: [
        for (var index = 0; index < numbers.length; index++)
          (
            bits: numbers[index],
            firstRow: _columnsClockRows - numbers[index].length,
            gapBefore: index == 0 ? 0 : dotSize * _unitGapInDots,
          ),
      ],
      labels: [
        if (l10n != null)
          for (var index = 0; index < numbers.length; index++)
            (text: labelTexts[index]!, firstColumn: index, columnCount: 1),
      ],
      rowCount: _columnsClockRows,
      dotSize: dotSize,
      litColor: litColor,
      dimColor: dimColor,
      labelStyle: labelStyle,
    ),
  );
}

/// Every decimal digit of hours, minutes and seconds as a binary number
/// (BCD). Labels are drawn if [l10n] is given.
BinaryClockDrawing binaryCodedDecimalDrawing({
  required DateTime wallClock,
  required bool showSeconds,
  required double dotSize,
  required Color litColor,
  required Color dimColor,
  AppLocalizations? l10n,
  TextStyle labelStyle = const TextStyle(),
}) {
  final bcd = TimeUtils.bcdTime(wallClock);
  final groups = [
    (bcd.hourTens, bcd.hourUnits),
    (bcd.minTens, bcd.minUnits),
    if (showSeconds) (bcd.secTens, bcd.secUnits),
  ];
  final labelTexts = [
    l10n?.labelHours,
    l10n?.labelMinutes,
    if (showSeconds) l10n?.labelSeconds,
  ];
  return _drawing(
    BinaryDotsPainter._(
      columns: [
        for (var group = 0; group < groups.length; group++)
          for (final (digit, bits) in [
            (0, groups[group].$1),
            (1, groups[group].$2),
          ])
            (
              bits: bits,
              firstRow: _bcdClockRows - bits.length,
              gapBefore: group == 0 && digit == 0
                  ? 0
                  : digit == 0
                  ? dotSize * _unitGapInDots
                  : dotSize * _digitGapInDots,
            ),
      ],
      labels: [
        if (l10n != null)
          for (var group = 0; group < groups.length; group++)
            (text: labelTexts[group]!, firstColumn: group * 2, columnCount: 2),
      ],
      rowCount: _bcdClockRows,
      dotSize: dotSize,
      litColor: litColor,
      dimColor: dimColor,
      labelStyle: labelStyle,
    ),
  );
}
