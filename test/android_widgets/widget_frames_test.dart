import 'dart:ui';
import 'package:epoch/android_widgets/widget_frames.dart';
import 'package:epoch/formatting/value_format_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:timezone/data/latest_all.dart' as tzd;

void main() {
  setUpAll(() async {
    tzd.initializeTimeZones();
    await initializeDateFormatting('en');
  });

  const settings = ValueFormatSettings();
  const english = Locale('en');
  final noon = DateTime.utc(2026, 6, 15, 12).millisecondsSinceEpoch ~/ 1000;

  Map<String, List<List<String>>> framesOf(
    List<String> values, {
    Locale locale = english,
    ValueFormatSettings formatSettings = settings,
  }) => computeFrames(
    valueStrings: values,
    startSecond: noon,
    count: 3,
    settings: formatSettings,
    locale: locale,
  );

  test('one two-line frame per second', () {
    expect(framesOf(['time/utc'])['time/utc'], [
      ['12:00:00', 'UTC (UTC+00:00)', '', ''],
      ['12:00:01', 'UTC (UTC+00:00)', '', ''],
      ['12:00:02', 'UTC (UTC+00:00)', '', ''],
    ]);
  });

  test('identical values are computed once', () {
    expect(framesOf(['time/utc', 'time/utc']).length, 1);
  });

  test('a named zone shows its wall clock and abbreviation', () {
    final frame = framesOf(['time/named:Europe/Berlin']).values.single.first;
    expect(frame[0], '14:00:00');
    expect(frame[1], contains('CEST'));
  });

  test('the language of the app applies', () {
    expect(
      framesOf([
        'fuzzyTime/utc',
      ], locale: const Locale('de')).values.single.first,
      ['zwölf Uhr', '', '1', ''],
    );
  });

  test('graphical and unreadable values have no entry', () {
    expect(framesOf(['analogClock12h/utc', 'garbage']), isEmpty);
  });
}
