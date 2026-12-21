import 'package:flutter_timezone/flutter_timezone.dart';

const _fallbackIanaZone = 'UTC';

/// The IANA zone of the device; UTC if it cannot be determined.
Future<String> loadSystemIanaZone() async {
  try {
    return (await FlutterTimezone.getLocalTimezone()).identifier;
  } catch (_) {
    return _fallbackIanaZone;
  }
}
