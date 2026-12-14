import '../models/time_value.dart';
import 'widget_graphics.dart';

/// The kinds of Android widgets; each has its own provider on the Kotlin side.
enum AndroidWidgetKind { text, graphic }

typedef WidgetConfigRequest = ({int widgetId, AndroidWidgetKind kind});

/// The value types the user can choose for a widget of [kind].
List<ValueType> widgetValueTypes(AndroidWidgetKind kind) => [
  for (final type in ValueType.values)
    if (isSupportedAsWidget(type) &&
        type.isGraphical == (kind == AndroidWidgetKind.graphic))
      type,
];
