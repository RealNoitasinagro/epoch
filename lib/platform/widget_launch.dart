import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/time_value.dart';

const _channel = MethodChannel('io.github.RealEarthling.epoch/launch');
const _methodTakeFocusValue = 'takeFocusValue';
const _methodFocusValue = 'focusValue';

/// The value of the widget that started the app, once; null otherwise or
/// on platforms without widgets.
Future<TimeValue?> takeLaunchFocusValue() async {
  if (kIsWeb) return null;
  try {
    final text = await _channel.invokeMethod<String>(_methodTakeFocusValue);
    return text == null ? null : TimeValue.fromPrefsString(text);
  } on MissingPluginException {
    return null; // Linux
  }
}

/// Calls [onValue] when a widget is tapped while the app is running.
void listenForLaunchFocusValues(void Function(TimeValue value) onValue) {
  if (kIsWeb) return;
  _channel.setMethodCallHandler((call) async {
    if (call.method != _methodFocusValue) return;
    final value = TimeValue.fromPrefsString(call.arguments as String);
    if (value != null) onValue(value);
  });
}
