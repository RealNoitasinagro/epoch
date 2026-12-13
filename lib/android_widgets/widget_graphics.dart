import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import '../formatting/value_format_settings.dart';
import '../models/time_value.dart';
import '../time/fuzzy_time.dart';
import '../time/zoned_moment.dart';
import '../widgets/clocks/analog_clock.dart';
import '../widgets/clocks/fuzzy_clock.dart';

typedef _PainterBuilder =
    CustomPainter Function(TimeValue value, DateTime wallClock, Color color);

CustomPainter _analogClock(
  DateTime wallClock,
  AnalogClockScale scale,
  Color color,
) => AnalogClockPainter(
  now: wallClock,
  scale: scale,
  showSeconds: false, // the second hand is turned natively
  color: color,
  fontFamily: null,
);

final Map<ValueType, _PainterBuilder> _painterBuilders = {
  ValueType.analogClock12h: (value, wallClock, color) =>
      _analogClock(wallClock, AnalogClockScale.twelveHour, color),
  ValueType.analogClock24h: (value, wallClock, color) =>
      _analogClock(wallClock, AnalogClockScale.twentyFourHour, color),
  ValueType.fuzzyClock: (value, wallClock, color) {
    final level = clampToFuzzyClockLevel(value.options.effectiveFuzzyLevel);
    return FuzzyClockPainter(
      cell: quantizeFuzzyTime(wallClock, level),
      level: level,
      color: color,
    );
  },
};

const _secondHandTypes = {ValueType.analogClock12h, ValueType.analogClock24h};

/// Whether [type] can be shown as a widget at all (for the type picker).
bool isSupportedAsWidget(ValueType type) =>
    !type.isGraphical || _painterBuilders.containsKey(type);

typedef GraphicRendering = ({Uint8List png, bool hasSecondHand});

/// The clock face of [timeValue] at [utcMoment] as a square PNG; null if
/// the type has no painter. [GraphicRendering.hasSecondHand] tells whether
/// the widget must turn a second hand over the image.
Future<GraphicRendering?> renderGraphic({
  required TimeValue timeValue,
  required DateTime utcMoment,
  required int sizePx,
  required Color color,
  required ValueFormatSettings settings,
}) async {
  final buildPainter = _painterBuilders[timeValue.valueType];
  if (buildPainter == null) return null;
  final wallClock = ZonedMoment.of(
    timeValue,
    utcMoment,
    settings.localIanaZone,
  ).wallClock;

  final recorder = ui.PictureRecorder();
  buildPainter(
    timeValue,
    wallClock,
    color,
  ).paint(Canvas(recorder), Size.square(sizePx.toDouble()));
  final image = await recorder.endRecording().toImage(sizePx, sizePx);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return (
    png: data!.buffer.asUint8List(),
    hasSecondHand:
        _secondHandTypes.contains(timeValue.valueType) &&
        settings.showsOptionalPart(timeValue),
  );
}
