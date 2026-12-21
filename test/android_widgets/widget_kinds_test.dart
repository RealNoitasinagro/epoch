import 'package:epoch/android_widgets/widget_graphics.dart';
import 'package:epoch/android_widgets/widget_kinds.dart';
import 'package:epoch/models/time_value.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('text widgets offer only text values', () {
    final types = widgetValueTypes(AndroidWidgetKind.text);
    expect(types, contains(ValueType.time));
    expect(types, contains(ValueType.fuzzyTime));
    expect(types.any((type) => type.isGraphical), isFalse);
  });

  test('every graphical type can be drawn', () {
    for (final type in ValueType.values.where((type) => type.isGraphical)) {
      expect(isSupportedAsWidget(type), isTrue, reason: type.name);
    }
    expect(widgetValueTypes(AndroidWidgetKind.graphic), [
      ValueType.sevenSegmentClock,
      ValueType.analogClock12h,
      ValueType.analogClock24h,
      ValueType.fuzzyClock,
      ValueType.binaryClockBcd,
      ValueType.binaryClockColumns,
    ]);
  });
}
