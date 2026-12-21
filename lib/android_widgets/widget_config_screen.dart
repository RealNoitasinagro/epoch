import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../app/epoch_app.dart';
import '../dialogs/edit_value_dialog.dart';
import '../dialogs/entry_picker.dart';
import '../models/time_value.dart';
import 'widget_kinds.dart';

const _channelName = 'io.github.RealEarthling.epoch/widget_config';
const _methodGetRequest = 'getRequest';
const _methodFinish = 'finish';
const _channel = MethodChannel(_channelName);

/// Which widget the system asks Epoch to configure; null if there is none.
Future<WidgetConfigRequest?> loadWidgetConfigRequest() async {
  final result = await _channel.invokeMapMethod<String, Object?>(
    _methodGetRequest,
  );
  final kind = AndroidWidgetKind.values
      .where((kind) => kind.name == (result?['kind'] as String?)?.toLowerCase())
      .firstOrNull;
  final widgetId = result?['widgetId'];
  if (kind == null || widgetId is! int) return null;
  return (widgetId: widgetId, kind: kind);
}

/// Ends the configuration: [valuePrefsString] saves it, null cancels.
Future<void> finishWidgetConfig(String? valuePrefsString) =>
    _channel.invokeMethod<void>(_methodFinish, {'value': valuePrefsString});

/// Start page of the configuration activity: the dialogs follow one another
/// without a page of their own.
class WidgetConfigScreen extends StatefulWidget {
  final WidgetConfigRequest request;

  const WidgetConfigScreen({super.key, required this.request});

  @override
  State<WidgetConfigScreen> createState() => _WidgetConfigScreenState();
}

class _WidgetConfigScreenState extends State<WidgetConfigScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _configure());
  }

  /// Picker, then options. Cancelling the options goes back to the picker,
  /// cancelling the picker cancels the widget.
  Future<void> _configure() async {
    while (mounted) {
      final app = EpochApp.of(context);
      final picked = await showEntryPicker(
        context,
        allowedTypes: widgetValueTypes(widget.request.kind),
        lmstMode: app.lmstMode,
        lmstLongitude: app.lmstLongitude,
        valueTypesOnly: true,
      );
      if (!mounted) return;
      if (picked is! TimeValue) return finishWidgetConfig(null);

      // Seconds cost power on a home screen: off unless chosen.
      final initial = picked.valueType.optionalPart == OptionalPart.none
          ? picked
          : picked.withShowOptionalPart(false);
      final configured = await showEditValueDialog(
        context,
        timeValue: initial,
        now: DateTime.now(),
        settings: app.formatSettings,
        showReset: false,
      );
      if (!mounted) return;
      if (configured != null) {
        return finishWidgetConfig(configured.toPrefsString());
      }
    }
  }

  @override
  Widget build(BuildContext context) => const Scaffold();
}
