import 'package:flutter/material.dart';
import '../app/layout_constants.dart';
import '../formatting/time_value_texts.dart';
import '../l10n/app_localizations.dart';
import '../models/astronomical_tab_config.dart';
import '../models/civil_tab_config.dart';
import '../models/curiosities_tab_config.dart';
import '../models/tab_entry.dart';
import '../models/technical_tab_config.dart';
import '../models/time_value.dart';
import '../settings/app_settings.dart';
import 'zone_picker.dart';

// Displays a two-step dialog: value type → timezone (if zone-dependent).
// [allowedTypes] restricts which types are shown; null means all types.
Future<TabEntry?> showEntryPicker(
  BuildContext context, {
  List<ValueType>? allowedTypes,
  List<TabEntry> existingEntries = const [],
  LmstMode lmstMode = LmstMode.off,
  double? lmstLongitude,
  bool valueTypesOnly =
      false, // hide divider/section options, e.g. for startup focus value
}) {
  return showDialog<TabEntry>(
    context: context,
    builder: (ctx) => _EntryPicker(
      allowedTypes: allowedTypes,
      existingEntries: existingEntries,
      lmstMode: lmstMode,
      lmstLongitude: lmstLongitude,
      valueTypesOnly: valueTypesOnly,
    ),
  );
}

class _EntryPicker extends StatefulWidget {
  final List<ValueType>? allowedTypes;
  final List<TabEntry> existingEntries;
  final LmstMode lmstMode;
  final double? lmstLongitude;
  final bool valueTypesOnly;

  const _EntryPicker({
    this.allowedTypes,
    this.existingEntries = const [],
    required this.lmstMode,
    this.lmstLongitude,
    this.valueTypesOnly = false,
  });

  @override
  State<_EntryPicker> createState() => _EntryPickerState();
}

enum _Step { valueType, zone }

class _EntryPickerState extends State<_EntryPicker> {
  _Step _step = _Step.valueType;
  ValueType? _type;

  bool _isAllowed(ValueType t) =>
      widget.allowedTypes == null || widget.allowedTypes!.contains(t);

  /// The variants a zone-independent value can have on a tab: what has
  /// elapsed and, where supported, what is left of the day.
  static List<TimeValue> _variantsOf(ValueType type) => [
    TimeValue(valueType: type, zone: const ZoneUtc()),
    if (type.supportsRemaining)
      TimeValue(
        valueType: type,
        zone: const ZoneUtc(),
        options: const ValueOptions(remaining: true),
      ),
  ];

  /// The first variant of a zone-independent value that is not on the tab yet.
  TimeValue? _firstFreeVariant(ValueType type) {
    final takenKeys = widget.existingEntries.map((entry) => entry.key).toSet();
    return _variantsOf(
      type,
    ).where((variant) => !takenKeys.contains(variant.key)).firstOrNull;
  }

  // Greyed out: LMST while it is not set up, and zone-independent values of
  // which every variant is already there. Zone-dependent values can always be
  // added (zone and clock change mode make for plenty of variants).
  bool _isDisabled(ValueType t) {
    if (t == ValueType.lmst) {
      if (widget.lmstMode == LmstMode.off) return true;
      if (widget.lmstLongitude == null) return true;
    }
    if (!t.isZoneIndependent) return false;
    return _firstFreeVariant(t) == null;
  }

  void _selectType(ValueType t) {
    if (t.isZoneIndependent) {
      Navigator.pop(
        context,
        _firstFreeVariant(t) ?? TimeValue(valueType: t, zone: const ZoneUtc()),
      );
    } else {
      setState(() {
        _type = t;
        _step = _Step.zone;
      });
    }
  }

  void _goBack() {
    setState(() {
      _step = _Step.valueType;
      _type = null;
    });
  }

  void _confirm(ZoneSpec zone) => Navigator.pop(
    context,
    TimeValue(valueType: _type!, zone: canonicalZoneSpec(zone)),
  );

  @override
  Widget build(BuildContext context) {
    return switch (_step) {
      _Step.valueType => _buildValueTypeStep(),
      _Step.zone => _buildZoneStep(),
    };
  }

  Widget _buildValueTypeStep() {
    final l10n = AppLocalizations.of(context)!;

    // Categories in display order; a category is only shown if at least one
    // of its types is allowed.
    final categories =
        [
              (title: l10n.tabCivil, types: civilTypes),
              (title: l10n.tabTechnical, types: technicalTypes),
              (title: l10n.tabAstronomical, types: astronomicalTypes),
              (title: l10n.tabCuriosities, types: curiosityTypes),
            ]
            .map(
              (category) => (
                title: category.title,
                types: category.types.where(_isAllowed).toList(),
              ),
            )
            .where((category) => category.types.isNotEmpty)
            .toList();
    final totalAllowed = categories.fold<int>(
      0,
      (total, category) => total + category.types.length,
    );

    return SimpleDialog(
      title: Text('${l10n.hintSelectValueType} ($totalAllowed)'),
      children: [
        for (var index = 0; index < categories.length; index++) ...[
          if (index > 0) const Divider(),
          _sectionLabel(
            context,
            categories[index].title,
            categories[index].types.length,
          ),
          ...categories[index].types.map((type) => _typeOption(context, type)),
        ],
        const Divider(),
        _structureOption(
          context,
          icon: Icons.horizontal_rule,
          label: l10n.hintAddDivider,
          onPressed: () =>
              Navigator.pop(context, TabDivider.generateDividerId()),
        ),
        _structureOption(
          context,
          icon: Icons.title,
          label: l10n.hintAddSectionHeader,
          onPressed: () => _addSection(context, l10n),
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.actionCancel),
          ),
        ),
      ],
    );
  }

  Widget _typeOption(BuildContext context, ValueType type) {
    final l10n = AppLocalizations.of(context)!;
    final disabled = _isDisabled(type);
    return SimpleDialogOption(
      onPressed: disabled ? null : () => _selectType(type),
      child: _typeLabel(
        context,
        localizedValueTypeLabel(type, l10n),
        disabled,
        !type.isZoneIndependent,
        type.isGraphical,
      ),
    );
  }

  /// Divider and section header options; disabled when only value types may
  /// be picked (e.g. for the startup focus value).
  Widget _structureOption(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    final dimmedColor = widget.valueTypesOnly
        ? Theme.of(context).colorScheme.onSurface.withAlpha(kAlphaMuted)
        : null;
    return SimpleDialogOption(
      onPressed: widget.valueTypesOnly ? null : onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: dimmedColor),
          const SizedBox(width: 8),
          Text(label, style: TextStyle(color: dimmedColor)),
        ],
      ),
    );
  }

  Widget _typeLabel(
    BuildContext context,
    String label,
    bool disabled,
    bool zoneDependent,
    bool isGraphical,
  ) {
    final color = disabled
        ? Theme.of(context).colorScheme.onSurface.withAlpha(kAlphaDisabled)
        : null;
    final fontStyle = isGraphical ? FontStyle.italic : FontStyle.normal;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(color: color, fontStyle: fontStyle),
        ),
        if (zoneDependent) ...[
          const SizedBox(width: 4),
          Icon(
            kIconTimeZoneIndicator,
            size: kIconSizeLabel,
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withAlpha(kAlphaMuted),
          ),
        ],
      ],
    );
  }

  Widget _buildZoneStep() {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      titlePadding: const EdgeInsets.fromLTRB(
        kTabHorizontalPadding,
        kTabVerticalPadding,
        kTabHorizontalPadding,
        kTabVerticalPadding,
      ),
      title: EntryPickerDialogTitle(
        superLabel: localizedValueTypeLabel(_type!, l10n),
        title: l10n.hintSelectTimezone,
        onBack: _goBack,
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      content: SizedBox(
        width: double.maxFinite,
        child: ZonePicker(onSelected: _confirm),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.actionCancel),
        ),
      ],
    );
  }

  Widget _sectionLabel(BuildContext context, String text, int count) => Padding(
    padding: const EdgeInsets.fromLTRB(
      kTabHorizontalPadding,
      kTabVerticalPadding,
      kTabHorizontalPadding,
      kTabVerticalPadding,
    ),
    child: Text(
      text.toUpperCase() + ' (${count})',
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: Theme.of(context).colorScheme.primary,
        letterSpacing: 1.5,
      ),
    ),
  );

  Future<void> _addSection(BuildContext context, AppLocalizations l10n) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.hintAddSectionHeader),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(labelText: l10n.labelNewSectionName),
          onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
        ),
        actions: [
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
    if (result == null || result.isEmpty) return;
    if (!context.mounted) return;
    Navigator.pop(context, TabSection.generateSectionId(result));
  }
}

// Shared dialog title widget, also used by timezone_search_screen.
class EntryPickerDialogTitle extends StatelessWidget {
  final String superLabel;
  final String title;
  final VoidCallback onBack;

  const EntryPickerDialogTitle({
    super.key,
    required this.superLabel,
    required this.title,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: l10n.hintBack,
          onPressed: onBack,
        ),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              superLabel,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withAlpha(kAlphaMuted),
              ),
            ),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
          ],
        ),
      ],
    );
  }
}
