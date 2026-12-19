import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import '../app/layout_constants.dart';
import '../formatting/value_format_settings.dart';
import '../models/time_value.dart';
import '../time/fuzzy_time.dart';
import '../time/zoned_moment.dart';
import '../widgets/clocks/analog_clock.dart';
import '../widgets/clocks/binary_dots_painter.dart';
import '../widgets/clocks/fuzzy_clock.dart';
import '../widgets/clocks/seven_segment_clock.dart';

/// The drawing is made at a reference size and scaled to the image.
const double _roundClockSide = 400;
const double _binaryDotSize = 20;
const double _sevenSegmentDigitHeight = 72;

typedef _Drawing = ({CustomPainter painter, Size size});
typedef _DrawingBuilder =
    _Drawing Function(
      TimeValue value,
      DateTime wallClock,
      Color color,
      ValueFormatSettings settings,
    );

_Drawing _analogClock(
  DateTime wallClock,
  AnalogClockScale scale,
  Color color,
) => (
  painter: AnalogClockPainter(
    now: wallClock,
    scale: scale,
    showSeconds: false, // the second hand is turned natively
    color: color,
    fontFamily: null,
  ),
  size: const Size.square(_roundClockSide),
);

/// Seconds are not shown on widgets, except for the second hand: every other
/// clock changes once a minute.
final Map<ValueType, _DrawingBuilder> _drawingBuilders = {
  ValueType.analogClock12h: (value, wallClock, color, settings) =>
      _analogClock(wallClock, AnalogClockScale.twelveHour, color),
  ValueType.analogClock24h: (value, wallClock, color, settings) =>
      _analogClock(wallClock, AnalogClockScale.twentyFourHour, color),
  ValueType.fuzzyClock: (value, wallClock, color, settings) {
    final level = clampToFuzzyClockLevel(value.options.effectiveFuzzyLevel);
    return (
      painter: FuzzyClockPainter(
        cell: quantizeFuzzyTime(wallClock, level),
        level: level,
        color: color,
      ),
      size: const Size.square(_roundClockSide),
    );
  },
  ValueType.sevenSegmentClock: (value, wallClock, color, settings) =>
      buildSevenSegmentPainter(
        now: wallClock,
        showSeconds: false,
        hourFormat24: settings.hourFormat24,
        color: color,
        digitHeight: _sevenSegmentDigitHeight,
      ),
  ValueType.binaryClockColumns: (value, wallClock, color, settings) =>
      binaryColumnsDrawing(
        wallClock: wallClock,
        showSeconds: false,
        dotSize: _binaryDotSize,
        litColor: color,
        dimColor: color.withAlpha(kAlphaMuted),
      ),
  ValueType.binaryClockBcd: (value, wallClock, color, settings) =>
      binaryCodedDecimalDrawing(
        wallClock: wallClock,
        showSeconds: false,
        dotSize: _binaryDotSize,
        litColor: color,
        dimColor: color.withAlpha(kAlphaMuted),
      ),
};

const _secondHandTypes = {ValueType.analogClock12h, ValueType.analogClock24h};

/// Whether [type] can be shown as a widget at all (for the type picker).
bool isSupportedAsWidget(ValueType type) =>
    !type.isGraphical || _drawingBuilders.containsKey(type);

typedef GraphicRendering = ({Uint8List png, bool hasSecondHand, String label});

/// The clock of [timeValue] at [utcMoment] as a PNG of [widthPx] x [heightPx],
/// centered and as large as fits; null if the type cannot be drawn.
/// [GraphicRendering.hasSecondHand] tells whether the widget must turn a
/// second hand over the image.
Future<GraphicRendering?> renderGraphic({
  required TimeValue timeValue,
  required DateTime utcMoment,
  required int widthPx,
  required int heightPx,
  required Color color,
  required ValueFormatSettings settings,
}) async {
  final buildDrawing = _drawingBuilders[timeValue.valueType];
  if (buildDrawing == null) return null;
  final wallClock = ZonedMoment.of(
    timeValue,
    utcMoment,
    settings.localIanaZone,
  ).wallClock;
  final drawing = buildDrawing(timeValue, wallClock, color, settings);

  // A square drawing gets a square image: the second hand, a square vector
  // in the widget, then matches the clock face at every widget shape.
  final isSquare = drawing.size.width == drawing.size.height;
  final imageWidth = isSquare ? math.min(widthPx, heightPx) : widthPx;
  final imageHeight = isSquare ? imageWidth : heightPx;
  final scale = math.min(
    imageWidth / drawing.size.width,
    imageHeight / drawing.size.height,
  );
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..translate(
      (imageWidth - drawing.size.width * scale) / 2,
      (imageHeight - drawing.size.height * scale) / 2,
    )
    ..scale(scale);
  drawing.painter.paint(canvas, drawing.size);
  final image = await recorder.endRecording().toImage(imageWidth, imageHeight);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return (
    png: data!.buffer.asUint8List(),
    hasSecondHand:
        _secondHandTypes.contains(timeValue.valueType) &&
        settings.showsOptionalPart(timeValue),
    label: timeValue.customLabel ?? '',
  );
}
