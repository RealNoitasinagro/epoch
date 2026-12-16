import 'package:flutter/material.dart';
import '../app/layout_constants.dart';
import '../formatting/fuzzy_time_words.dart';
import '../formatting/time_value_texts.dart';
import '../formatting/value_format_settings.dart';
import '../l10n/app_localizations.dart';
import '../models/time_value.dart';
import '../time/fuzzy_time.dart';
import '../time/time_utils.dart';
import '../time/zoned_moment.dart';
import '../widgets/clocks/fuzzy_clock.dart';

typedef _EditResult = ({
  String? label,
  TimezoneClockChangeMode mode,
  bool? showOptionalPart,
  bool? showDetails,
  bool remaining,
  FuzzyTimeLevel? fuzzyLevel,
});

/// Dialog to edit the options of [timeValue]; the updated value, or null if
/// cancelled. [now] and [settings] only serve the previews and defaults.
Future<TimeValue?> showEditValueDialog(
  BuildContext context, {
  required TimeValue timeValue,
  required DateTime now,
  required ValueFormatSettings settings,
  bool showReset = true,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final ianaZone = timeValue.ianaZoneFor(settings.localIanaZone) ?? 'UTC';
  final hasDst = TimeUtils.hasDaylightSavingTime(ianaZone);
  final isZoneDependent = !timeValue.isZoneIndependent;
  final optionalPart = timeValue.valueType.optionalPart;
  final optionalPartShownByDefault = settings.showsOptionalPartByDefault(
    timeValue.valueType,
  );
  final detailsShownByDefault = settings.showsDetailsByDefault(
    timeValue.valueType,
  );
  final detailsHaveGlobalSetting =
      timeValue.valueType.detailsLineHasGlobalSetting;

  bool? selectedShowOptionalPart = timeValue.showOptionalPart;
  bool? selectedShowDetails = timeValue.showDetails;
  TimezoneClockChangeMode selectedMode = timeValue.timezoneClockChangeMode;
  bool selectedRemaining = timeValue.remaining;

  final fuzzyLevels = timeValue.valueType.fuzzyLevels;
  final effectiveFuzzyLevel = timeValue.options.effectiveFuzzyLevel;
  FuzzyTimeLevel selectedFuzzyLevel = fuzzyLevels.contains(effectiveFuzzyLevel)
      ? effectiveFuzzyLevel
      : kMaxFuzzyClockLevel;
  final fuzzyWallClock = ZonedMoment.of(
    timeValue,
    now.toUtc(),
    settings.localIanaZone,
  ).wallClock;

  final controller = TextEditingController(
    text: timeValue.customLabel ?? timeValue.localizedDisplayLabel(l10n),
  );

  final result = await showDialog<_EditResult>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => AlertDialog(
        scrollable: true,
        title: Text(l10n.hintEditTimeValue),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              autofocus: !hasDst,
              decoration: InputDecoration(
                labelText: l10n.labelNewLabel,
                hintText: timeValue.localizedDisplayLabel(l10n),
              ),
            ),
            if (fuzzyLevels.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                l10n.labelFuzzyTimePrecision,
                style: Theme.of(ctx).textTheme.labelMedium?.copyWith(
                  color: Theme.of(ctx).colorScheme.primary,
                  letterSpacing: 1.5,
                ),
              ),
              Slider(
                value: fuzzyLevels.indexOf(selectedFuzzyLevel).toDouble(),
                max: (fuzzyLevels.length - 1).toDouble(),
                divisions: fuzzyLevels.length - 1,
                onChanged: (position) => setDialogState(
                  () => selectedFuzzyLevel = fuzzyLevels[position.round()],
                ),
              ),
              // Name and an example at the current time, so that the steps of
              // the slider speak for themselves.
              Row(
                children: [
                  Text(
                    '${fuzzyLevelName(selectedFuzzyLevel, l10n)}: ',
                    style: const TextStyle(fontStyle: FontStyle.italic),
                  ),
                  if (timeValue.valueType == ValueType.fuzzyTime)
                    Text(
                      fuzzyTimeText(
                        quantizeFuzzyTime(fuzzyWallClock, selectedFuzzyLevel),
                        selectedFuzzyLevel,
                        l10n,
                      ),
                      style: const TextStyle(fontFamily: kFontFamilyDefault),
                    ),
                ],
              ),
            ],
            if (isZoneDependent && hasDst && timeValue.zone is ZoneNamed) ...[
              const SizedBox(height: 16),
              Text(
                l10n.settingsDstMode,
                style: Theme.of(ctx).textTheme.labelMedium?.copyWith(
                  color: Theme.of(ctx).colorScheme.primary,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 4),
              RadioGroup<TimezoneClockChangeMode>(
                groupValue: selectedMode,
                onChanged: (mode) {
                  if (mode == null) return;
                  setDialogState(() => selectedMode = mode);
                },
                child: Column(
                  children: [
                    for (final (mode, title) in [
                      (TimezoneClockChangeMode.auto, l10n.settingsDstAuto),
                      (
                        TimezoneClockChangeMode.forceDst,
                        l10n.settingsDstAlwaysOn,
                      ),
                      (
                        TimezoneClockChangeMode.forceStandard,
                        l10n.settingsDstAlwaysOff,
                      ),
                    ])
                      RadioListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        title: Text(title),
                        value: mode,
                      ),
                  ],
                ),
              ),
            ],
            if (optionalPart != OptionalPart.none) ...[
              const SizedBox(height: 12),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                tristate: true,
                title: Text(
                  optionalPart == OptionalPart.decimals
                      ? l10n.labelShowDecimals
                      : l10n.labelShowSeconds,
                ),
                subtitle: selectedShowOptionalPart == null
                    ? Text(
                        l10n.labelDefaultState(
                          optionalPartShownByDefault
                              ? l10n.settingsOn
                              : l10n.settingsOff,
                        ),
                      )
                    : null,
                value: selectedShowOptionalPart,
                onChanged: (value) =>
                    setDialogState(() => selectedShowOptionalPart = value),
              ),
            ],
            if (timeValue.valueType.hasDetailsLine)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                tristate: detailsHaveGlobalSetting,
                title: Text(l10n.labelShowDetails),
                subtitle:
                    detailsHaveGlobalSetting && selectedShowDetails == null
                    ? Text(
                        l10n.labelDefaultState(
                          detailsShownByDefault
                              ? l10n.settingsOn
                              : l10n.settingsOff,
                        ),
                      )
                    : null,
                value: detailsHaveGlobalSetting
                    ? selectedShowDetails
                    : selectedShowDetails ?? true,
                // Two states: "on" is the default and stored as "not set".
                onChanged: (value) => setDialogState(
                  () => selectedShowDetails = detailsHaveGlobalSetting
                      ? value
                      : (value == true ? null : false),
                ),
              ),
            if (timeValue.valueType.supportsRemaining)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text(l10n.labelShowRemaining),
                value: selectedRemaining,
                onChanged: (value) =>
                    setDialogState(() => selectedRemaining = value ?? false),
              ),
          ],
        ),
        actions: [
          if (showReset)
            TextButton(
              onPressed: () => Navigator.pop(ctx, (
                label: null,
                mode: TimezoneClockChangeMode.auto,
                showOptionalPart: null,
                showDetails: null,
                remaining: false,
                fuzzyLevel: null,
              )),
              child: Text(l10n.hintResetToDefaults),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx), // null = cancel
            child: Text(l10n.actionCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, (
              label: controller.text.trim(),
              mode: selectedMode,
              showOptionalPart: selectedShowOptionalPart,
              showDetails: selectedShowDetails,
              remaining: selectedRemaining,
              fuzzyLevel: selectedFuzzyLevel,
            )),
            child: const Text('OK'),
          ),
        ],
      ),
    ),
  );
  if (result == null) return null;

  final labelIsDefault =
      result.label == null ||
      result.label!.isEmpty ||
      (timeValue.customLabel == null &&
          result.label == timeValue.localizedDisplayLabel(l10n));
  return timeValue
      .withCustomLabel(labelIsDefault ? null : result.label)
      .withTimezoneClockChangeMode(result.mode)
      .withShowOptionalPart(result.showOptionalPart)
      .withShowDetails(result.showDetails)
      .withRemaining(result.remaining)
      .withFuzzyLevel(result.fuzzyLevel);
}
