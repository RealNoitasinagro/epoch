import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../app/epoch_app.dart';
import '../app/layout_constants.dart';
import '../app/theme_colors.dart';
import '../dialogs/dial_picker.dart';
import '../dialogs/zone_picker.dart';
import '../formatting/time_value_texts.dart';
import '../formatting/value_info.dart';
import '../l10n/app_localizations.dart';
import '../models/time_value.dart';
import '../settings/time_shift_start.dart';
import '../time/effective_clock.dart';
import '../time/seconds_ticker.dart';
import '../time/time_shift_input.dart';
import '../time/time_utils.dart';
import '../time/wall_clock_in_zone.dart';
import '../time/zone_abbreviations.dart';
import '../time/zone_rules.dart';
import '../time_zone_search/generated/iana_links_snapshot.g.dart';
import '../time_zone_search/zones.dart';
import '../widgets/app_snack_bar.dart';
import '../widgets/info_content.dart';
import '../widgets/section_header.dart';
import '../widgets/value_tiles/copy_value_button.dart';

enum _TimeUnit { hour, minute, second }

class TimeShiftScreen extends StatefulWidget {
  const TimeShiftScreen({super.key});

  @override
  State<TimeShiftScreen> createState() => _TimeShiftScreenState();
}

class _TimeShiftScreenState extends State<TimeShiftScreen> {
  static final _firstSelectableDate = DateTime(1970, 1, 1);
  static final _lastSelectableDate = DateTime(2038, 1, 19);

  late bool _frozen;
  late bool _zoneAsLocal;
  late bool _focusIndicatorEnabled;

  /// The zone the moment is entered and shown in. Not a setting of its own:
  /// it only becomes part of the preferences with a saved start value.
  late ZoneSpec _zone;

  TimeShiftStart? _savedStart;

  /// Wall-clock reading in [_zone] (a UTC-kind DateTime, only the fields
  /// count). Null as long as the user has not edited anything: the shown
  /// values then follow the live clock.
  DateTime? _editedWallClock;

  final _inputController = TextEditingController();

  /// The scale the user picked; null: the only fitting one, if there is one.
  ValueType? _chosenScale;

  DateTime get _displayedWallClock =>
      _editedWallClock ?? wallClockOf(EffectiveClock.now().toUtc(), _zone);

  /// The shown moment as an instant, in whole seconds. For the live clock it
  /// is the real instant, which keeps the repeated hour of a clock change
  /// apart.
  DateTime get _displayedInstant {
    final edited = _editedWallClock;
    final instant = edited == null
        ? EffectiveClock.now().toUtc()
        : instantOfWallClock(edited, _zone);
    return DateTime.utc(
      instant.year,
      instant.month,
      instant.day,
      instant.hour,
      instant.minute,
      instant.second,
    );
  }

  /// What "local" should stand for after Apply: the chosen zone, or the zone
  /// of the device (null).
  String? get _virtualLocalIanaZone =>
      _zoneAsLocal ? virtualLocalIanaZoneOf(_zone) : null;

  /// Apply would change something: values were edited, or the freeze setting
  /// or what "local" stands for differs from the one in effect.
  bool get _canSetAppClock =>
      _editedWallClock != null ||
      _frozen != EffectiveClock.isFrozen ||
      _virtualLocalIanaZone != EffectiveClock.virtualLocalIanaZone;

  /// Reset would change something: the app clock is shifted, or the page
  /// holds unapplied edits.
  bool get _canReturnToSystemTime =>
      EffectiveClock.isShifted || _editedWallClock != null;

  void _onTick() {
    if (mounted && _editedWallClock == null) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _focusIndicatorEnabled = EpochApp.of(context).focusTimeShiftIndicator;
    _frozen = EffectiveClock.isFrozen;
    _zoneAsLocal = EffectiveClock.hasVirtualLocalZone;
    _zone = EffectiveClock.isShifted ? activeTimeShiftZone : const ZoneLocal();
    if (EffectiveClock.isShifted && EffectiveClock.isFrozen) {
      _inputController.text = activeTimeShiftInputText;
      _chosenScale = activeTimeShiftInputScale;
    }
    SecondsTicker.instance.addListener(_onTick);
    _loadSavedStart();
  }

  @override
  void dispose() {
    SecondsTicker.instance.removeListener(_onTick);
    _inputController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedStart() async {
    final savedStart = await loadTimeShiftStart();
    if (!mounted) return;
    setState(() => _savedStart = savedStart);
  }

  void _showHelp(AppLocalizations l10n) {
    final blocks = [
      InfoParagraph(
        l10n.timeShiftHint(l10n.timeShiftApply, l10n.timeShiftReset),
      ),
      InfoParagraph(l10n.timeShiftHintInput(l10n.timeShiftApply)),
      InfoHeading(l10n.timeShiftRangeHeading),
      InfoParagraph(
        l10n.timeShiftHintRange(
          EffectiveClock.earliestMomentText,
          EffectiveClock.latestMomentText,
        ),
      ),
      InfoHeading(l10n.timeShiftInputRangesHeading),
      for (final range in timeShiftInputRanges())
        InfoParagraph(
          '*${localizedValueTypeLabel(range.type, l10n)}*:\n'
          '`${range.first}` – `${range.last}`',
        ),
    ];
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Text(l10n.pageTimeShift),
        content: InfoContent(blocks: blocks),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  static String _wallClockText(DateTime moment) {
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${moment.year.toString().padLeft(4, '0')}-${twoDigits(moment.month)}-'
        '${twoDigits(moment.day)} ${twoDigits(moment.hour)}:'
        '${twoDigits(moment.minute)}:${twoDigits(moment.second)}';
  }

  void _showOutOfRange() {
    showAppSnackBar(
      context,
      AppLocalizations.of(context)!.timeShiftOutOfRange(
        EffectiveClock.earliestMomentText,
        EffectiveClock.latestMomentText,
      ),
      duration: kSnackBarStandard,
    );
  }

  /// Whether [zone] is the zone of the device: "local" already means it.
  bool _isSystemZone(ZoneSpec zone) {
    if (zone is ZoneLocal) return true;
    if (zone is! ZoneNamed) return false;
    String canonical(String ianaZone) =>
        ianaLinksSnapshot[ianaZone] ?? ianaZone;
    return canonical(zone.ianaZone) ==
        canonical(EpochApp.of(context).systemIanaZone);
  }

  Future<void> _pickZone() async {
    final zone = await showZonePicker(context);
    if (zone == null || !mounted) return;
    setState(() {
      // The same moment, read in the new zone (nothing to convert while the
      // live clock is shown):
      final edited = _editedWallClock;
      if (edited != null) {
        _editedWallClock = wallClockOf(instantOfWallClock(edited, _zone), zone);
      }
      _zone = zone;
      if (_isSystemZone(zone)) _zoneAsLocal = false; // nothing to redefine
    });
  }

  void _updateMoment({
    int? year,
    int? month,
    int? day,
    int? hour,
    int? minute,
    int? second,
  }) {
    final current = _displayedWallClock;
    // UTC has no clock changes, so this keeps exactly what was requested:
    final requested = DateTime.utc(
      year ?? current.year,
      month ?? current.month,
      day ?? current.day,
      hour ?? current.hour,
      minute ?? current.minute,
      second ?? current.second,
    );
    // A zone with clock changes may not know that reading:
    final used = wallClockOf(instantOfWallClock(requested, _zone), _zone);
    setState(() => _editedWallClock = used);
    _syncInputFromChips();
    final requestedText = _wallClockText(requested);
    final usedText = _wallClockText(used);
    if (requestedText != usedText) {
      showAppSnackBar(
        context,
        AppLocalizations.of(
          context,
        )!.timeShiftSkippedTime(requestedText, usedText),
        duration: kSnackBarLong,
      );
    }
  }

  Future<void> _editDate({required bool startWithYear}) async {
    final current = _displayedWallClock;
    final currentDate = DateTime(current.year, current.month, current.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: currentDate.isBefore(_firstSelectableDate)
          ? _firstSelectableDate
          : currentDate.isAfter(_lastSelectableDate)
          ? _lastSelectableDate
          : currentDate,
      firstDate: _firstSelectableDate,
      lastDate: _lastSelectableDate,
      initialDatePickerMode: startWithYear
          ? DatePickerMode.year
          : DatePickerMode.day,
    );
    if (picked == null || !mounted) return;
    _updateMoment(year: picked.year, month: picked.month, day: picked.day);
  }

  Future<void> _editTimeUnit(_TimeUnit unit) async {
    final l10n = AppLocalizations.of(context)!;
    final current = _displayedWallClock;
    final (title, scale, initialValue) = switch (unit) {
      _TimeUnit.hour => (l10n.timeShiftHours, DialScale.hours24, current.hour),
      _TimeUnit.minute => (
        l10n.timeShiftMinutes,
        DialScale.sixty,
        current.minute,
      ),
      _TimeUnit.second => (
        l10n.timeShiftSeconds,
        DialScale.sixty,
        current.second,
      ),
    };
    final picked = await showDialPicker(
      context,
      title: title,
      scale: scale,
      initialValue: initialValue,
    );
    if (picked == null || !mounted) return;
    _updateMoment(
      hour: unit == _TimeUnit.hour ? picked : null,
      minute: unit == _TimeUnit.minute ? picked : null,
      second: unit == _TimeUnit.second ? picked : null,
    );
  }

  void _apply() {
    final instant = _displayedInstant;
    if (!EffectiveClock.isSupported(instant)) {
      _showOutOfRange();
      return;
    }
    activeTimeShiftZone = _zone;
    activeTimeShiftInputText = _inputController.text;
    activeTimeShiftInputScale = _chosenScale ?? _evaluateInput().scale;
    if (_editedWallClock == null && _frozen == EffectiveClock.isFrozen) {
      // Only "local" changes, the time stays exactly as it is:
      EffectiveClock.setVirtualLocalZone(_virtualLocalIanaZone);
    } else {
      EffectiveClock.shiftTo(
        instant,
        frozen: _frozen,
        virtualLocalIanaZone: _virtualLocalIanaZone,
      );
    }
    Navigator.pop(context);
  }

  /// Why Apply is disabled; null while it is enabled.
  String? _applyDisabledReason(AppLocalizations l10n) {
    final status = _evaluateInput().status;
    if (status != TimeShiftInputStatus.empty &&
        status != TimeShiftInputStatus.ok) {
      return switch (status) {
        TimeShiftInputStatus.needsScale => l10n.timeShiftInputNeedsScale,
        TimeShiftInputStatus.differsFromChips =>
          l10n.timeShiftApplyReasonMismatch,
        _ => l10n.timeShiftApplyReasonInvalid,
      };
    }
    if (_canSetAppClock) return null;
    return EffectiveClock.isShifted
        ? l10n.timeShiftApplyReasonAlreadyApplied
        : l10n.timeShiftApplyReasonNoChange;
  }

  void _resetToSystemTime() {
    EffectiveClock.reset();
    activeTimeShiftInputText = '';
    activeTimeShiftInputScale = null;
    Navigator.pop(context);
  }

  Future<void> _saveStartValue() async {
    final l10n = AppLocalizations.of(context)!;
    final instant = _displayedInstant;
    if (!EffectiveClock.isSupported(instant)) {
      _showOutOfRange();
      return;
    }
    final start = TimeShiftStart(
      momentUtc: instant,
      frozen: _frozen,
      zone: _zone,
      zoneAsLocal: _zoneAsLocal,
    );
    await saveTimeShiftStart(start);
    if (!mounted) return;
    setState(() => _savedStart = start);
    showAppSnackBar(
      context,
      l10n.timeShiftStartSaved,
      duration: kSnackBarShort,
    );
  }

  Future<void> _removeStartValue() async {
    final l10n = AppLocalizations.of(context)!;
    await clearTimeShiftStart();
    if (!mounted) return;
    setState(() => _savedStart = null);
    showAppSnackBar(
      context,
      l10n.timeShiftStartRemoved,
      duration: kSnackBarShort,
    );
  }

  Widget _segmentRow(List<Widget> segments, String separator) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var index = 0; index < segments.length; index++) ...[
          if (index > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 14, left: 4, right: 4),
              child: Text(
                separator,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
          segments[index],
        ],
      ],
    );
  }

  /// Sets the date (or the time of day) back to the current system values
  /// (read in the chosen zone), leaving the other part as configured.
  void _adoptSystemValues({required bool date}) {
    final system = wallClockOf(EffectiveClock.systemTime().toUtc(), _zone);
    if (date) {
      _updateMoment(year: system.year, month: system.month, day: system.day);
    } else {
      _updateMoment(
        hour: system.hour,
        minute: system.minute,
        second: system.second,
      );
    }
  }

  Widget _plainSectionHeader(String label) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: kTabHorizontalPadding),
    child: SectionHeader(label: label),
  );

  /// Section header of the date or the time, with the button that takes over
  /// the system values.
  Widget _momentSectionHeader(String label, {required bool date}) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: kTabHorizontalPadding),
      child: Row(
        children: [
          Expanded(child: SectionHeader(label: label)),
          Tooltip(
            message: date
                ? l10n.timeShiftHintResetToSystemDate(l10n.timeShiftApply)
                : l10n.timeShiftHintResetToSystemTime(l10n.timeShiftApply),
            child: IconButton(
              icon: const Icon(Icons.restart_alt),
              onPressed: () => _adoptSystemValues(date: date),
            ),
          ),
        ],
      ),
    );
  }

  String _zoneTitle(ZoneSpec zone, AppLocalizations l10n) => switch (zone) {
    ZoneLocal() => l10n.actionZoneLocal,
    ZoneUtc() => l10n.actionZoneUtc,
    ZoneNamed(ianaZone: final ianaZone) => _namedZoneTitle(
      ianaZone,
      l10n.localeName,
    ),
  };

  String _namedZoneTitle(String ianaZone, String locale) {
    final canonicalZone = ianaLinksSnapshot[ianaZone] ?? ianaZone;
    final entry = tzDatabase
        .where((entry) => entry.ianaZoneId == canonicalZone)
        .firstOrNull;
    return entry?.displayTitle(locale) ?? ianaZone;
  }

  /// IANA name (also for the system zone), then abbreviation and offset at
  /// the shown moment, in the style of the time zone search.
  String _zoneSubtitle() {
    final ianaZone = switch (_zone) {
      ZoneLocal() => EpochApp.of(context).systemIanaZone,
      ZoneUtc() => null,
      ZoneNamed(ianaZone: final name) => name,
    };
    final instant = _displayedInstant;
    final offsetText = formatUtcOffset(
      offsetInZone(instant, _zone),
      withUtcPrefix: true,
    );
    if (ianaZone == null) return offsetText;
    final abbreviation = localizeTimezoneAbbr(
      TimeUtils.inZone(instant, ianaZone).timeZone.abbreviation,
      EpochApp.of(context).locale?.languageCode ?? 'en',
    );
    return '$ianaZone  ·  $abbreviation  $offsetText';
  }

  Widget _zoneTile(AppLocalizations l10n) {
    return ListTile(
      leading: const Icon(kIconTimeZoneIndicator),
      title: Text(_zoneTitle(_zone, l10n)),
      subtitle: Text(
        _zoneSubtitle(),
        style: const TextStyle(fontFamily: kFontFamilyDefault),
      ),
      trailing: const Icon(Icons.edit_outlined),
      onTap: _pickZone,
    );
  }

  /// The zone of a saved start value as the config knows it: "Local", "UTC"
  /// or the IANA name.
  String _startZoneText(ZoneSpec zone, AppLocalizations l10n) => switch (zone) {
    ZoneLocal() => l10n.labelLocal,
    ZoneUtc() => l10n.actionZoneUtc,
    ZoneNamed(ianaZone: final ianaZone) => ianaZone,
  };

  String _startSummary(AppLocalizations l10n, TimeShiftStart start) {
    final zone =
        _startZoneText(start.zone, l10n) +
        (start.zoneAsLocal ? ' = ${l10n.labelLocal.toLowerCase()}' : '');
    final momentUtc = start.momentUtc;
    if (momentUtc == null) return l10n.timeShiftStartSummaryPlaceOnly(zone);
    final moment = _wallClockText(wallClockOf(momentUtc, start.zone));
    return start.frozen
        ? l10n.timeShiftStartSummaryFrozen(moment, zone)
        : l10n.timeShiftStartSummaryRunning(moment, zone);
  }

  Widget _buildStartValue(AppLocalizations l10n) {
    final savedStart = _savedStart;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: kTabHorizontalPadding,
        vertical: kTabVerticalPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.timeShiftStartHint,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: mutedColor(context)),
          ),
          const SizedBox(height: 12),
          Text(
            savedStart == null
                ? l10n.timeShiftStartNone
                : _startSummary(l10n, savedStart),
            style: const TextStyle(fontFamily: kFontFamilyDefault),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  icon: const Icon(Icons.save_outlined),
                  label: Text(l10n.timeShiftStartSave),
                  onPressed: _inputAllowsApply ? _saveStartValue : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.timeShiftStartRemove),
                  onPressed: savedStart != null ? _removeStartValue : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// The input as it stands, compared with the date and time shown. A moment
  /// in the repeated hour of a clock change is the second occurrence, which
  /// the chips cannot express: they count as the same if they read the same.
  TimeShiftInput _evaluateInput() {
    final result = evaluateTimeShiftInput(
      _inputController.text,
      _chosenScale,
      _displayedInstant,
    );
    final moment = result.moment;
    if (result.status == TimeShiftInputStatus.differsFromChips &&
        moment != null &&
        wallClockOf(moment, _zone) == _displayedWallClock) {
      return (
        status: TimeShiftInputStatus.ok,
        scale: result.scale,
        moment: moment,
      );
    }
    return result;
  }

  bool get _inputAllowsApply {
    final status = _evaluateInput().status;
    return status == TimeShiftInputStatus.empty ||
        status == TimeShiftInputStatus.ok;
  }

  /// Typing or choosing a scale: the date and time follow the input.
  void _applyInputToChips() {
    final moment = _evaluateInput().moment;
    setState(() {
      if (moment != null) _editedWallClock = wallClockOf(moment, _zone);
    });
  }

  /// The date and time changed: where the scale is known, the field shows
  /// the moment on it. Without a known scale the field stays as typed.
  void _syncInputFromChips() {
    final scale = _chosenScale ?? _evaluateInput().scale;
    if (scale == null) return;
    final value = valueOfMoment(scale, _displayedInstant);
    if (value == null) return;
    _inputController.text = formatTimeShiftValue(scale, value);
  }

  void _onScaleChosen(ValueType? scale) {
    setState(() => _chosenScale = scale);
    if (_inputController.text.trim().isEmpty) {
      // Nothing typed yet: show the moment of the chips on this scale. It
      // must stand still for that, a running clock would never match.
      setState(() => _editedWallClock ??= _displayedWallClock);
      _syncInputFromChips();
    } else {
      _applyInputToChips();
    }
  }

  void _clearInput() {
    _inputController.clear();
    setState(() => _chosenScale = null);
  }

  void _copyInput({required bool withLabel}) {
    final text = _inputController.text.trim();
    final scale = _chosenScale ?? _evaluateInput().scale;
    if (text.isEmpty || scale == null) return;
    final l10n = AppLocalizations.of(context)!;
    final label = localizedValueTypeLabel(scale, l10n);
    Clipboard.setData(ClipboardData(text: withLabel ? '$label: $text' : text));
    showAppSnackBar(
      context,
      withLabel
          ? l10n.messageCopiedWithLabel(label)
          : l10n.messageCopiedValueOnly(label),
      duration: withLabel ? kSnackBarStandard : kSnackBarShort,
    );
  }

  /// The keyboard's "done": say what is wrong, the field only shows a hint.
  void _onInputSubmitted(String _) {
    final l10n = AppLocalizations.of(context)!;
    switch (_evaluateInput().status) {
      case TimeShiftInputStatus.notANumber:
        showAppSnackBar(
          context,
          l10n.timeShiftInputNotANumber,
          duration: kSnackBarStandard,
        );
      case TimeShiftInputStatus.outOfRange:
        _showOutOfRange();
      default:
        break;
    }
  }

  List<ValueType> _scaleChoices() {
    final number = parseTimeShiftNumber(_inputController.text);
    final candidates = number == null ? <ValueType>[] : candidateScales(number);
    final choices = candidates.length > 1 ? candidates : timeShiftInputTypes;
    final chosen = _chosenScale;
    return chosen != null && !choices.contains(chosen)
        ? [...choices, chosen]
        : choices;
  }

  Widget _buildInputSection(AppLocalizations l10n) {
    final input = _evaluateInput();
    final message = switch (input.status) {
      TimeShiftInputStatus.notANumber => l10n.timeShiftInputNotANumber,
      TimeShiftInputStatus.outOfRange => l10n.timeShiftInputOutOfRange,
      _ => null,
    };
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: kTabHorizontalPadding,
          ),
          child: Row(
            children: [
              Expanded(child: SectionHeader(label: l10n.timeShiftInput)),
              IconButton(
                icon: const Icon(Icons.clear),
                tooltip: l10n.timeShiftInputClear,
                onPressed: _inputController.text.isEmpty && _chosenScale == null
                    ? null
                    : _clearInput,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: SizedBox(
            width: 320,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _inputController,
                        keyboardType: const TextInputType.numberWithOptions(
                          signed: true,
                          decimal: true,
                        ),
                        inputFormatters: [TimeShiftInputFormatter()],
                        style: const TextStyle(fontFamily: kFontFamilyDefault),
                        decoration: InputDecoration(
                          errorText: message,
                          helperText:
                              input.status == TimeShiftInputStatus.needsScale
                              ? l10n.timeShiftInputNeedsScale
                              : null,
                          isDense: true,
                        ),
                        onChanged: (_) => _applyInputToChips(),
                        onSubmitted: _onInputSubmitted,
                      ),
                    ),
                    CopyValueButton(
                      tooltip: l10n.hintCopyToClipboard,
                      color: mutedColor(context),
                      onCopy: _copyInput,
                    ),
                  ],
                ),
                Builder(
                  builder: (context) {
                    final colorScheme = Theme.of(context).colorScheme;
                    final textStyle = Theme.of(context).textTheme.bodyMedium;
                    final choices = _scaleChoices();
                    final selected = _chosenScale ?? input.scale;
                    return DropdownButton<ValueType>(
                      isExpanded: true,
                      hint: Text(l10n.timeShiftInputScale, style: textStyle),
                      value: choices.contains(selected) ? selected : null,
                      style: textStyle,
                      iconEnabledColor: colorScheme.primary,
                      underline: Container(
                        height: 1,
                        color: mutedColor(context),
                      ),
                      items: [
                        for (final type in choices)
                          DropdownMenuItem(
                            value: type,
                            child: Text(
                              localizedValueTypeLabel(type, l10n),
                              style: textStyle,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: _onScaleChosen,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final moment = _displayedWallClock;
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    const sectionPadding = EdgeInsets.symmetric(
      horizontal: kTabHorizontalPadding,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.pageTimeShift),
        actionsPadding: sectionPadding,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: l10n.hintHelp,
            onPressed: () => _showHelp(l10n),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: kTabVerticalPadding),
        children: [
          _plainSectionHeader(l10n.timeShiftZone),
          const SizedBox(height: 8),
          _zoneTile(l10n),
          SwitchListTile(
            secondary: const Icon(kIconTimeShiftPlace),
            title: Text(l10n.timeShiftZoneAsLocal),
            subtitle: Text(l10n.timeShiftZoneAsLocalSub),
            value: _zoneAsLocal,
            onChanged: _isSystemZone(_zone)
                ? null
                : (value) => setState(() => _zoneAsLocal = value),
          ),
          _momentSectionHeader(l10n.timeShiftDate, date: true),
          const SizedBox(height: 8),
          _segmentRow([
            _ValueSegment(
              caption: l10n.labelYear,
              value: moment.year.toString().padLeft(4, '0'),
              width: 104,
              onPressed: () => _editDate(startWithYear: true),
            ),
            _ValueSegment(
              caption: l10n.labelMonth,
              value: twoDigits(moment.month),
              onPressed: () => _editDate(startWithYear: false),
            ),
            _ValueSegment(
              caption: l10n.labelDay,
              value: twoDigits(moment.day),
              onPressed: () => _editDate(startWithYear: false),
            ),
          ], '-'),
          _momentSectionHeader(l10n.timeShiftTime, date: false),
          const SizedBox(height: 8),
          _segmentRow([
            _ValueSegment(
              caption: l10n.labelHours,
              value: twoDigits(moment.hour),
              onPressed: () => _editTimeUnit(_TimeUnit.hour),
            ),
            _ValueSegment(
              caption: l10n.labelMinutes,
              value: twoDigits(moment.minute),
              onPressed: () => _editTimeUnit(_TimeUnit.minute),
            ),
            _ValueSegment(
              caption: l10n.labelSeconds,
              value: twoDigits(moment.second),
              onPressed: () => _editTimeUnit(_TimeUnit.second),
            ),
          ], ':'),
          const SizedBox(height: 16),
          _buildInputSection(l10n),
          const SizedBox(height: 16),
          SwitchListTile(
            secondary: const Icon(Icons.pause_circle_outline),
            title: Text(l10n.timeShiftFrozen),
            subtitle: Text(
              _frozen ? l10n.timeShiftFrozenSubOn : l10n.timeShiftFrozenSubOff,
            ),
            value: _frozen,
            onChanged: (value) => setState(() => _frozen = value),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: sectionPadding,
            child: Row(
              children: [
                Expanded(
                  child: Tooltip(
                    message:
                        _applyDisabledReason(l10n) ?? l10n.timeShiftHintApply,
                    child: FilledButton.icon(
                      icon: const Icon(kIconTimeShift),
                      label: Text(l10n.timeShiftApply),
                      onPressed: _canSetAppClock && _inputAllowsApply
                          ? _apply
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Tooltip(
                    message: l10n.timeShiftHintReset,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.restart_alt),
                      label: Text(l10n.timeShiftReset),
                      onPressed: _canReturnToSystemTime
                          ? _resetToSystemTime
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: kDividerHeight),
          SwitchListTile(
            secondary: const Icon(Icons.fullscreen),
            title: Text(l10n.timeShiftFocusIndicator),
            subtitle: Text(l10n.timeShiftFocusIndicatorSub),
            value: _focusIndicatorEnabled,
            onChanged: (value) {
              setState(() => _focusIndicatorEnabled = value);
              EpochApp.of(context).setFocusTimeShiftIndicator(value);
            },
          ),
          const SizedBox(height: 16),
          _plainSectionHeader(l10n.timeShiftStartSection),
          _buildStartValue(l10n),
        ],
      ),
    );
  }
}

/// One tappable part of a date or time (e.g. "2026" or "14"), with a caption.
class _ValueSegment extends StatelessWidget {
  final String caption;
  final String value;
  final double width;
  final VoidCallback onPressed;

  const _ValueSegment({
    required this.caption,
    required this.value,
    required this.onPressed,
    this.width = 72,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          caption,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            letterSpacing: 1.5,
            color: mutedColor(context),
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: width,
          height: 56,
          child: OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
            child: Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontFamily: kFontFamilyDefault,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
