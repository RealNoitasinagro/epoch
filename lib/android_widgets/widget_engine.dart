import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzd;
import '../formatting/value_format_settings.dart';
import '../models/time_value.dart';
import '../platform/system_zone.dart';
import '../settings/app_settings.dart';
import 'widget_frames.dart';
import 'widget_graphics.dart';

const _channelName = 'io.github.RealEarthling.epoch/widget';
const _methodReady = 'ready';
const _methodComputeFrames = 'computeFrames';
const _methodRenderGraphic = 'renderGraphic';

/// Runs in the headless engine of the widget service and answers its
/// requests. Widgets show the system time, so Time Shift does not apply.
///
/// computeFrames: `values` (list of prefs strings), `startSecond` (Unix),
/// `count` -> map of prefs string to a list of `[line1, line2]`.
/// renderGraphic: `value` (prefs string), `epochMillis`, `widthPx`, `heightPx`,
/// `colorArgb` -> map with `png` and `secondHand`, or null.
Future<void> runWidgetEngine() async {
  WidgetsFlutterBinding.ensureInitialized();
  tzd.initializeTimeZones();

  const channel = MethodChannel(_channelName);
  channel.setMethodCallHandler((call) async {
    final arguments = call.arguments as Map<Object?, Object?>;
    return switch (call.method) {
      _methodComputeFrames => _handleComputeFrames(arguments),
      _methodRenderGraphic => _handleRenderGraphic(arguments),
      _ => throw MissingPluginException(),
    };
  });
  await channel.invokeMethod<void>(_methodReady);
}

typedef _Environment = ({ValueFormatSettings settings, Locale locale});

/// The current global settings. The app runs in another isolate and may have
/// changed them since the last request, so the cache is refreshed first.
Future<_Environment> _loadEnvironment() async {
  await (await SharedPreferences.getInstance()).reload();
  final locale = await loadEffectiveLocale();
  await initializeDateFormatting(locale.languageCode);
  final settings = await loadValueFormatSettings(
    localIanaZone: await loadSystemIanaZone(),
  );
  return (settings: settings, locale: locale);
}

Future<Map<String, List<List<String>>>> _handleComputeFrames(
  Map<Object?, Object?> arguments,
) async {
  final environment = await _loadEnvironment();
  return computeFrames(
    valueStrings: (arguments['values'] as List<Object?>).cast<String>(),
    startSecond: (arguments['startSecond'] as num).toInt(),
    count: (arguments['count'] as num).toInt(),
    settings: environment.settings,
    locale: environment.locale,
  );
}

Future<Map<String, Object>?> _handleRenderGraphic(
  Map<Object?, Object?> arguments,
) async {
  final timeValue = TimeValue.fromPrefsString(arguments['value'] as String);
  if (timeValue == null) return null;
  final environment = await _loadEnvironment();
  final rendering = await renderGraphic(
    timeValue: timeValue,
    utcMoment: DateTime.fromMillisecondsSinceEpoch(
      (arguments['epochMillis'] as num).toInt(),
      isUtc: true,
    ),
    widthPx: (arguments['widthPx'] as num).toInt(),
    heightPx: (arguments['heightPx'] as num).toInt(),
    color: Color((arguments['colorArgb'] as num).toInt()),
    settings: environment.settings,
  );
  if (rendering == null) return null;
  return {
    'png': rendering.png,
    'secondHand': rendering.hasSecondHand,
    'label': rendering.label,
  };
}
