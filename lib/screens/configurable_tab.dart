import 'package:flutter/material.dart';
import '../app/day_quarter_color.dart';
import '../app/epoch_app.dart';
import '../app/layout_constants.dart';
import '../dialogs/entry_picker.dart';
import '../formatting/fuzzy_time_words.dart';
import '../formatting/time_value_texts.dart';
import '../formatting/value_display.dart';
import '../l10n/app_localizations.dart';
import '../models/tab_entry.dart';
import '../models/time_value.dart';
import '../settings/app_settings.dart';
import '../time/fuzzy_time.dart';
import '../time/time_utils.dart';
import '../time/zoned_moment.dart';
import '../widgets/app_snack_bar.dart';
import '../widgets/clocks/fuzzy_clock.dart';
import '../widgets/clocks/graphical_clock.dart';
import '../widgets/section_header.dart';
import '../widgets/value_tiles/dst_status_icon.dart';
import '../widgets/value_tiles/time_graphical_row.dart';
import '../widgets/value_tiles/time_string_row.dart';
import '../widgets/value_tiles/value_tile.dart';

/// One id per entry, unique even if entries repeat: the first entry keeps its
/// key, later ones get a counter ("time/utc", "time/utc#1", ...).
List<String> uniqueEntryIds(List<TabEntry> entries) {
  final occurrences = <String, int>{};
  return [
    for (final entry in entries)
      () {
        final earlier = occurrences.update(
          entry.key,
          (count) => count + 1,
          ifAbsent: () => 0,
        );
        return earlier == 0 ? entry.key : '${entry.key}#$earlier';
      }(),
  ];
}

/// The first value that is shown a second time, or null.
TimeValue? firstDuplicateValue(List<TabEntry> entries) {
  final seenKeys = <String>{};
  for (final value in entries.whereType<TimeValue>()) {
    if (!seenKeys.add(value.key)) return value;
  }
  return null;
}

// A fully configurable tab used by both Civil and custom Watchlist tabs.
// [entries] and [onEntriesChanged] are managed by the parent.
class ConfigurableTab extends StatefulWidget {
  final DateTime now;
  final List<TabEntry> entries;
  final int maxEntries;
  final ValueChanged<List<TabEntry>> onEntriesChanged;
  final List<TabEntry> defaultEntries; // used by "reset to defaults"

  const ConfigurableTab({
    super.key,
    required this.now,
    required this.entries,
    required this.onEntriesChanged,
    required this.defaultEntries,
    this.maxEntries = 30,
  });

  @override
  State<ConfigurableTab> createState() => _ConfigurableTabState();
}

class _ConfigurableTabState extends State<ConfigurableTab> {
  bool _editMode = false;
  final Set<String> _checked = {};
  ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _toggleEditMode() {
    if (_editMode) {
      final duplicate = firstDuplicateValue(widget.entries);
      if (duplicate != null) {
        final l10n = AppLocalizations.of(context)!;
        showAppSnackBar(
          context,
          l10n.messageDuplicateValue(duplicate.localizedDisplayLabel(l10n)),
          duration: kSnackBarLongest,
        );
        return; // stay in edit mode until the duplicate is resolved
      }
      // leaving edit mode: clean trailing entries
      final cleaned = _cleanTrailing(widget.entries.toList());
      if (cleaned.length != widget.entries.length) {
        widget.onEntriesChanged(cleaned);
      }
    }

    // The display list and the edit list are different widgets. A new
    // ScrollPosition starts at the controller's initialScrollOffset, so a
    // fresh controller that starts at the current offset avoids a first frame
    // at the top (which a later jumpTo could only repair one frame too late).
    final savedOffset = _scrollController.hasClients
        ? _scrollController.offset
        : 0.0;
    final previousController = _scrollController;
    setState(() {
      _scrollController = ScrollController(initialScrollOffset: savedOffset);
      _editMode = !_editMode;
      if (!_editMode) _checked.clear();
    });
    // The old list is gone after this frame, so its controller can go too:
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => previousController.dispose(),
    );
  }

  int get _valueCount => widget.entries.whereType<TimeValue>().length;

  void _resetToDefaults() {
    _checked.clear();
    widget.onEntriesChanged(_cleanTrailing(List.of(widget.defaultEntries)));
    setState(() {});
  }

  bool get _allChecked {
    final ids = uniqueEntryIds(widget.entries);
    return ids.isNotEmpty && ids.every(_checked.contains);
  }

  void _toggleMasterCheck() {
    setState(() {
      if (_allChecked) {
        _checked.clear();
      } else {
        _checked.addAll(uniqueEntryIds(widget.entries));
      }
    });
  }

  void _removeChecked() {
    final ids = uniqueEntryIds(widget.entries);
    final updated = [
      for (var index = 0; index < ids.length; index++)
        if (!_checked.contains(ids[index])) widget.entries[index],
    ];
    _checked.clear();
    widget.onEntriesChanged(updated);
    setState(() {});
  }

  void _removeEntry(String id, int index) {
    final updated = List<TabEntry>.of(widget.entries)..removeAt(index);
    _checked.remove(id);
    widget.onEntriesChanged(updated);
  }

  Widget _entryCheckbox(BuildContext context, String id) {
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      width: 40,
      height: 40,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() {
          if (_checked.contains(id)) {
            _checked.remove(id);
          } else {
            _checked.add(id);
          }
        }),
        child: Tooltip(
          message: _checked.contains(id) ? l10n.hintDeselect : l10n.hintSelect,
          child: Checkbox(
            value: _checked.contains(id),
            tristate: false,
            // onChanged: null disables the checkbox's own tap handling;
            // taps are handled by the GestureDetector above for a larger hit area.
            onChanged: null,
          ),
        ),
      ),
    );
  }

  Future<void> _showLabelDialog(
    BuildContext context,
    AppLocalizations l10n, {
    required String title,
    required String labelText,
    required String initialText,
    required String hintText,
    String? resetLabel,
    required ValueChanged<String?> onResult,
  }) async {
    final controller = TextEditingController(text: initialText);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(labelText: labelText, hintText: hintText),
          onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
        ),
        actions: [
          if (resetLabel != null)
            TextButton(
              onPressed: () => Navigator.pop(ctx, ''),
              child: Text(resetLabel),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.actionCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (result == null) return;
    onResult(result);
  }

  Future<void> _editLabel(
    BuildContext context,
    TimeValue timeValue,
    AppLocalizations l10n,
    int index,
  ) async {
    final app = EpochApp.of(context);
    final settings = app.formatSettings;
    final localIanaZone = settings.localIanaZone;
    final ianaZone = switch (timeValue.zone) {
      ZoneLocal() => localIanaZone,
      ZoneNamed(ianaZone: final z) => z,
      ZoneUtc() => 'UTC',
    };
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
    FuzzyTimeLevel effectiveFuzzyLevel = timeValue.options.effectiveFuzzyLevel;
    FuzzyTimeLevel selectedFuzzyLevel =
        fuzzyLevels.contains(effectiveFuzzyLevel)
        ? effectiveFuzzyLevel
        : kMaxFuzzyClockLevel;
    final fuzzyWallClock = ZonedMoment.of(
      timeValue,
      widget.now.toUtc(),
      settings.localIanaZone,
    ).wallClock;

    final controller = TextEditingController(
      text: timeValue.customLabel ?? timeValue.localizedDisplayLabel(l10n),
    );

    final result =
        await showDialog<
          ({
            String? label,
            TimezoneClockChangeMode mode,
            bool reset,
            bool? showOptionalPart,
            bool? showDetails,
            bool remaining,
            FuzzyTimeLevel? fuzzyLevel,
          })
        >(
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
                  if (timeValue.valueType.fuzzyLevels.isNotEmpty) ...[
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
                        () =>
                            selectedFuzzyLevel = fuzzyLevels[position.round()],
                      ),
                    ),
                    // Name and an example at the current time, so that the
                    // steps of the slider speak for themselves.
                    Row(
                      children: [
                        Text(
                          '${fuzzyLevelName(selectedFuzzyLevel, l10n)}: ',
                          style: const TextStyle(fontStyle: FontStyle.italic),
                        ),
                        if (timeValue.valueType == ValueType.fuzzyTime)
                          Text(
                            '${fuzzyTimeText(quantizeFuzzyTime(fuzzyWallClock, selectedFuzzyLevel), selectedFuzzyLevel, l10n)}',
                            style: const TextStyle(
                              fontFamily: fontFamilyDefault,
                            ),
                          ),
                      ],
                    ),
                  ],
                  if (isZoneDependent &&
                      hasDst &&
                      timeValue.zone is ZoneNamed) ...[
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
                            (
                              TimezoneClockChangeMode.auto,
                              l10n.settingsDstAuto,
                            ),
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
                  if (optionalPart != OptionalPart.none) ...<Widget>[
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
                      onChanged: (value) => setDialogState(
                        () => selectedShowOptionalPart = value,
                      ),
                    ),
                  ],
                  if (timeValue.valueType.hasDetailsLine)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      tristate: detailsHaveGlobalSetting,
                      title: Text(l10n.labelShowDetails),
                      subtitle:
                          detailsHaveGlobalSetting &&
                              selectedShowDetails == null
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
                      onChanged: (value) => setDialogState(
                        () => selectedRemaining = value ?? false,
                      ),
                    ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, (
                    label: null,
                    mode: TimezoneClockChangeMode.auto,
                    reset: true,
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
                    reset: false,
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
    if (result == null) return;
    final newLabel = result.reset
        ? null
        : (timeValue.customLabel == null &&
                  result.label == timeValue.localizedDisplayLabel(l10n) ||
              result.label!.isEmpty)
        ? null
        : result.label;
    final newMode = result.reset ? TimezoneClockChangeMode.auto : result.mode;
    final newShowOptionalPart = result.reset ? null : result.showOptionalPart;
    final newShowDetails = result.reset ? null : result.showDetails;

    final updated = List<TabEntry>.of(widget.entries);
    updated[index] = timeValue
        .withCustomLabel(newLabel)
        .withTimezoneClockChangeMode(newMode)
        .withShowOptionalPart(newShowOptionalPart)
        .withShowDetails(newShowDetails)
        .withRemaining(result.reset ? false : result.remaining)
        .withFuzzyLevel(result.reset ? null : result.fuzzyLevel);
    widget.onEntriesChanged(updated);
  }

  Future<void> _editSectionLabel(
    BuildContext context,
    TabSection s,
    AppLocalizations l10n,
  ) async {
    final currentLabel = s.localizedLabel(l10n);
    await _showLabelDialog(
      context,
      l10n,
      title: l10n.hintEditSectionHeader,
      labelText: l10n.labelNewSectionName,
      initialText: currentLabel,
      hintText: currentLabel,
      onResult: (result) {
        if (result == null || result.isEmpty) return;
        final updated = List<TabEntry>.of(widget.entries);
        final index = updated.indexWhere((e) => e.key == s.key);
        if (index == -1) return;
        updated[index] = s.withLabel(result);
        widget.onEntriesChanged(updated);
      },
    );
  }

  Future<void> _showAddDialog() async {
    final l10n = AppLocalizations.of(context)!;
    int timeValueEntries = widget.entries.where((e) => e is TimeValue).length;
    if (timeValueEntries >= widget.maxEntries) {
      showAppSnackBar(
        context,
        l10n.messageMaxValues(widget.maxEntries),
        duration: kSnackBarStandard,
      );
      return;
    }

    final app = EpochApp.of(context);
    final result = await showEntryPicker(
      context,
      existingEntries: widget.entries,
      lmstMode: app.lmstMode,
      lmstLongitude: app.lmstLongitude,
    );
    if (result == null) return;

    widget.onEntriesChanged([...widget.entries, result]);
  }

  Widget _buildDisplayList(AppLocalizations l10n, String locale) {
    final ids = uniqueEntryIds(widget.entries);
    return ListView.separated(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(
        kTabHorizontalPadding,
        kTabVerticalPadding,
        kTabHorizontalPadding,
        80,
      ),
      itemCount: widget.entries.length,
      separatorBuilder: (_, __) => const SizedBox.shrink(),
      itemBuilder: (context, index) {
        final entry = widget.entries[index];
        return Padding(
          key: ValueKey(ids[index]),
          padding: EdgeInsets.only(
            bottom: _getItemPadding(index, widget.entries),
          ),
          child: _buildTabEntry(context, entry, ids[index], null, l10n, locale),
        );
      },
    );
  }

  Widget _buildEditList(AppLocalizations l10n, String locale) {
    final ids = uniqueEntryIds(widget.entries);
    return ReorderableListView.builder(
      scrollController: _scrollController,
      buildDefaultDragHandles: false,
      padding: const EdgeInsets.fromLTRB(
        kTabHorizontalPadding,
        kTabVerticalPadding,
        kTabHorizontalPadding,
        80,
      ),
      itemCount: widget.entries.length,
      onReorderItem: (oldIndex, newIndex) {
        final updated = List<TabEntry>.of(widget.entries);
        final item = updated.removeAt(oldIndex);
        updated.insert(newIndex, item);
        widget.onEntriesChanged(updated);
      },
      itemBuilder: (context, index) {
        final entry = widget.entries[index];
        final bottomPadding = _getItemPadding(index, widget.entries);
        return Padding(
          key: ValueKey(ids[index]),
          padding: EdgeInsets.only(bottom: bottomPadding),
          child: _buildTabEntry(
            context,
            entry,
            ids[index],
            index,
            l10n,
            locale,
          ),
        );
      },
    );
  }

  double _getItemPadding(int index, List<TabEntry> entries) {
    if (index >= entries.length - 1) return 0.0;
    final currentEntry = entries[index];
    final nextEntry = entries[index + 1];
    if (currentEntry is TabDivider || nextEntry is TabDivider) return 0.0;
    return kEntrySpacing;
  }

  Widget _buildTabEntry(
    BuildContext context,
    TabEntry entry,
    String id,
    int? editIndex,
    AppLocalizations l10n,
    String locale,
  ) {
    return switch (entry) {
      TimeValue tv => _buildRow(context, tv, id, editIndex, l10n, locale),
      TabDivider d => _buildDividerEntry(context, d, id, editIndex),
      TabSection s => _buildSectionEntry(context, s, id, editIndex, l10n),
      TabEntry() => throw StateError('Unknown TabEntry subtype: $entry'),
    };
  }

  Widget _buildDividerEntry(
    BuildContext context,
    TabDivider d,
    String id,
    int? editIndex,
  ) {
    if (editIndex == null) {
      return const Divider(height: kDividerHeight);
    }
    return Dismissible(
      key: ValueKey(id),
      direction: DismissDirection.endToStart,
      background: _dismissBackground(),
      onDismissed: (_) => _removeEntry(id, editIndex),
      child: SizedBox(
        height: kDividerHeight,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            kTabHorizontalPadding,
            0,
            kTabHorizontalPadding,
            0,
          ),
          child: Row(
            children: [
              const Expanded(child: Divider(height: 0)),
              const SizedBox(width: 8),
              const SizedBox(width: 40),
              ReorderableDragStartListener(
                index: editIndex,
                child: SizedBox(
                  width: 40,
                  height: kDividerHeight,
                  child: Icon(
                    Icons.drag_handle,
                    size: kIconSizeDefault,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withAlpha(kAlphaMuted),
                  ),
                ),
              ),
              _entryCheckbox(context, id),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionEntry(
    BuildContext context,
    TabSection s,
    String id,
    int? editIndex,
    AppLocalizations l10n,
  ) {
    if (editIndex == null) {
      return SizedBox(
        height: kSectionHeaderHeight,
        child: Align(
          alignment: Alignment.centerLeft,
          child: SectionHeader(label: s.localizedLabel(l10n)),
        ),
      );
    }
    return Dismissible(
      key: ValueKey(id),
      direction: DismissDirection.endToStart,
      background: _dismissBackground(),
      onDismissed: (_) => _removeEntry(id, editIndex),
      child: SizedBox(
        height: kSectionHeaderHeight,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 0, kTabHorizontalPadding, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: SectionHeader(label: s.localizedLabel(l10n))),
              SizedBox(
                width: 40,
                height: kSectionHeaderHeight,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    Icons.edit,
                    size: kIconSizeDefault,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withAlpha(kAlphaMuted),
                  ),
                  tooltip: l10n.hintEditSectionHeader,
                  onPressed: () => _editSectionLabel(context, s, l10n),
                ),
              ),
              ReorderableDragStartListener(
                index: editIndex,
                child: SizedBox(
                  width: 40,
                  height: kSectionHeaderHeight,
                  child: Icon(
                    Icons.drag_handle,
                    size: kIconSizeDefault,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withAlpha(kAlphaMuted),
                  ),
                ),
              ),
              _entryCheckbox(context, id),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(
    BuildContext context,
    TimeValue timeValue,
    String id,
    int? editIndex, // null = view mode
    AppLocalizations l10n,
    String locale,
  ) {
    final app = EpochApp.of(context);
    final settings = app.formatSettings;
    final isGraphical = timeValue.valueType.isGraphical;

    // View mode: delegate to Row widgets (they handle info/copy themselves)
    if (editIndex == null) {
      if (isGraphical) {
        return TimeGraphicalRow(
          key: ValueKey(id),
          timeValue: timeValue,
          now: widget.now,
        );
      }
      return TimeStringRow(
        key: ValueKey(id),
        timeValue: timeValue,
        now: widget.now,
        locale: locale,
      );
    }

    // Edit mode: build ValueTile directly with edit action slots
    final moment = ZonedMoment.of(
      timeValue,
      widget.now.toUtc(),
      settings.localIanaZone,
    );

    final display = computeDisplay(
      timeValue,
      widget.now,
      locale,
      l10n,
      settings: settings,
    );
    final label = computeLabel(l10n, timeValue, settings.longitude);

    final Color? dayQuarterColor =
        app.dayQuarterColor &&
            app.themeMode != AppThemeMode.night &&
            !timeValue.isZoneIndependent
        ? dayQuarterColorOfHour(moment.wallClock.hour)
        : null;

    late final Widget clock;
    if (isGraphical) {
      clock = buildGraphicalClock(
        valueType: timeValue.valueType,
        now: moment.wallClock,
        l10n: l10n,
        showSeconds: settings.showsOptionalPart(timeValue),
        hourFormat24: settings.hourFormat24,
        segmentColor: graphicalClockColor(
          app.themeMode,
          Theme.of(context).brightness,
        ),
        fuzzyLevel: timeValue.options.effectiveFuzzyLevel,
      );
    }

    return Dismissible(
      key: ValueKey(id),
      direction: DismissDirection.endToStart,
      background: _dismissBackground(),
      onDismissed: (_) {
        final updated = List<TabEntry>.of(widget.entries);
        updated.removeAt(editIndex);
        _checked.remove(id);
        widget.onEntriesChanged(updated);
      },
      child: ValueTile(
        label: label,
        showZoneIndicator: !timeValue.isZoneIndependent,
        showPinnedIndicator: timeValue.isPinned(
          widget.now.toUtc(),
          settings.localIanaZone,
        ),
        dstStatusIndicator: timeValue.dstStatusIcon(
          widget.now.toUtc(),
          settings.localIanaZone,
        ),
        height: isGraphical ? ValueTile.graphicTileHeight : null,
        content: isGraphical
            ? GraphicValueContent(
                clock: clock,
                dayQuarterColor: dayQuarterColor,
              )
            : TextValueContent(
                line1: display.line1,
                line2: display.line2,
                equalLines: timeValue.valueType.showsTwoEqualLines,
                dayQuarterColor: dayQuarterColor,
              ),
        actionSlots: _editActionSlots(context, timeValue, id, editIndex, l10n),
      ),
    );
  }

  Widget _dismissBackground() => Container(
    alignment: Alignment.centerRight,
    padding: const EdgeInsets.only(right: 16),
    color: Colors.redAccent.withAlpha(kAlphaMuted),
    child: const Icon(Icons.delete_outline, color: Colors.white),
  );

  List<Widget?> _editActionSlots(
    BuildContext context,
    TimeValue timeValue,
    String id,
    int index,
    AppLocalizations l10n,
  ) {
    return [
      IconButton(
        icon: const Icon(Icons.edit, size: kIconSizeDefault),
        color: Theme.of(context).colorScheme.onSurface.withAlpha(kAlphaMuted),
        tooltip: l10n.hintEditTimeValue,
        onPressed: () => _editLabel(context, timeValue, l10n, index),
      ),
      ReorderableDragStartListener(
        index: index,
        child: Icon(
          Icons.drag_handle,
          size: kIconSizeDefault,
          color: Theme.of(context).colorScheme.onSurface.withAlpha(kAlphaMuted),
        ),
      ),
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() {
          if (_checked.contains(id)) {
            _checked.remove(id);
          } else {
            _checked.add(id);
          }
        }),
        child: Tooltip(
          message: _checked.contains(id) ? l10n.hintDeselect : l10n.hintSelect,
          child: Checkbox(
            value: _checked.contains(id),
            tristate: false,
            onChanged: null,
          ),
        ),
      ),
    ];
  }

  List<TabEntry> _cleanTrailing(List<TabEntry> entries) {
    final result = entries.toList();
    while (result.isNotEmpty && result.last is! TimeValue) {
      result.removeLast();
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();

    return Column(
      children: [
        _EditToolbar(
          editMode: _editMode,
          allChecked: _allChecked,
          anyChecked: _checked.isNotEmpty,
          timeValueCount: _valueCount,
          onToggleEditMode: _toggleEditMode,
          onToggleMasterCheck: _toggleMasterCheck,
          onDeleteChecked: _removeChecked,
          onResetDefaults: _resetToDefaults,
        ),
        Expanded(
          child: widget.entries.isEmpty && !_editMode
              ? const _EmptyTabHint()
              : _editMode
              ? _buildEditList(l10n, locale)
              : _buildDisplayList(l10n, locale),
        ),
        if (_editMode)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Align(
                alignment: Alignment.centerRight,
                child: FloatingActionButton(
                  tooltip: l10n.hintAddValue,
                  onPressed: _showAddDialog,
                  child: const Icon(Icons.add),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ── Toolbar ───────────────────────────────────────────────────────────────────

class _EditToolbar extends StatelessWidget {
  final bool editMode;
  final bool allChecked;
  final bool anyChecked;
  final int timeValueCount;
  final VoidCallback onToggleEditMode;
  final VoidCallback onToggleMasterCheck;
  final VoidCallback onDeleteChecked;
  final VoidCallback onResetDefaults;

  const _EditToolbar({
    required this.editMode,
    required this.allChecked,
    required this.anyChecked,
    required this.timeValueCount,
    required this.onToggleEditMode,
    required this.onToggleMasterCheck,
    required this.onDeleteChecked,
    required this.onResetDefaults,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        kTabHorizontalPadding,
        kTabVerticalPadding,
        kTabHorizontalPadding,
        kTabVerticalPadding,
      ),
      child: Row(
        children: [
          Text(
            l10n.dataTabValueCount(timeValueCount),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withAlpha(kAlphaMuted),
            ),
          ),
          const Spacer(),
          if (editMode && anyChecked)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              color: Colors.redAccent,
              tooltip: l10n.hintRemoveSelected,
              onPressed: onDeleteChecked,
            ),
          if (editMode)
            IconButton(
              icon: const Icon(Icons.restart_alt),
              tooltip: l10n.hintResetToDefaults,
              onPressed: onResetDefaults,
            ),
          IconButton(
            icon: Icon(editMode ? Icons.check : Icons.edit),
            tooltip: editMode ? l10n.hintDoneEditing : l10n.hintEditLayout,
            onPressed: onToggleEditMode,
          ),
          if (editMode)
            Tooltip(
              message: allChecked ? l10n.hintDeselectAll : l10n.hintSelectAll,
              child: Checkbox(
                value: allChecked,
                tristate: false,
                onChanged: (_) => onToggleMasterCheck(),
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyTabHint extends StatelessWidget {
  const _EmptyTabHint();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Text(
          l10n.messageEmptyTab,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withAlpha(kAlphaDisabled),
          ),
        ),
      ),
    );
  }
}
