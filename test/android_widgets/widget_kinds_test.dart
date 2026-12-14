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

  test('graphic widgets offer only the graphics that can be drawn', () {
    expect(widgetValueTypes(AndroidWidgetKind.graphic), [
      ValueType.analogClock12h,
      ValueType.analogClock24h,
      ValueType.fuzzyClock,
    ]);
  });
}
