import 'package:flutter/material.dart';
import '../../app/day_quarter_color.dart';
import '../../app/epoch_app.dart';
import '../../app/layout_constants.dart';
import '../../formatting/time_value_texts.dart';
import '../../l10n/app_localizations.dart';
import '../../settings/app_settings.dart';
import '../../time/zoned_moment.dart';
import '../clocks/graphical_clock.dart';
import 'dst_status_icon.dart';
import 'time_value_row.dart';
import 'value_tile.dart';

class TimeGraphicalRow extends TimeValueRow {
  const TimeGraphicalRow({
    super.key,
    required super.timeValue,
    required super.now,
  });

  @override
  Widget build(BuildContext context) {
    final app = EpochApp.of(context);
    final settings = app.formatSettings;
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final localIanaZone = EpochApp.of(context).localIanaZone;
    final moment = ZonedMoment.of(timeValue, now, localIanaZone);

    final Color? dayQuarterColor =
        app.dayQuarterColor &&
            app.themeMode != AppThemeMode.night &&
            !timeValue.isZoneIndependent
        ? dayQuarterColorOfHour(moment.wallClock.hour)
        : null;

    final Widget clock = buildGraphicalClock(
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

    return ValueTile(
      label: timeValue.localizedDisplayLabel(l10n),
      showZoneIndicator: !timeValue.isZoneIndependent,
      showPinnedIndicator: timeValue.isPinned(now.toUtc(), localIanaZone),
      dstStatusIndicator: timeValue.dstStatusIcon(now.toUtc(), localIanaZone),
      height: ValueTile.graphicTileHeight,
      content: Tooltip(
        message: l10n.hintFocusScreenOpen,
        waitDuration: const Duration(milliseconds: 1000),
        child: GraphicValueContent(
          clock: clock,
          dayQuarterColor: dayQuarterColor,
          onDoubleTap: () => openFocusScreen(context, locale),
        ),
      ),
      actionSlots: [
        IconButton(
          icon: const Icon(Icons.info_outline, size: kIconSizeDefault),
          color: Theme.of(context).colorScheme.onSurface.withAlpha(kAlphaMuted),
          tooltip: l10n.hintAboutThisValue,
          onPressed: () => showInfo(context, l10n),
        ),
        null,
        null,
      ],
    );
  }
}
