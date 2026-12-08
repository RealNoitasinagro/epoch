import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionDeleteTab.
  ///
  /// In en, this message translates to:
  /// **'Delete tab'**
  String get actionDeleteTab;

  /// No description provided for @actionExitApp.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get actionExitApp;

  /// No description provided for @actionHideTab.
  ///
  /// In en, this message translates to:
  /// **'Hide tab'**
  String get actionHideTab;

  /// No description provided for @actionRenameTab.
  ///
  /// In en, this message translates to:
  /// **'Rename tab'**
  String get actionRenameTab;

  /// No description provided for @actionZoneLocal.
  ///
  /// In en, this message translates to:
  /// **'Local (system timezone)'**
  String get actionZoneLocal;

  /// No description provided for @actionZoneNamed.
  ///
  /// In en, this message translates to:
  /// **'Named time zone'**
  String get actionZoneNamed;

  /// No description provided for @actionZoneUtc.
  ///
  /// In en, this message translates to:
  /// **'UTC'**
  String get actionZoneUtc;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Epoch'**
  String get appName;

  /// No description provided for @dataDateSub.
  ///
  /// In en, this message translates to:
  /// **'week {week} · day {day}'**
  String dataDateSub(int week, int day);

  /// No description provided for @dataTabValueCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{no values} =1{1 value} other{{count} values}}'**
  String dataTabValueCount(num count);

  /// No description provided for @dialogAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get dialogAbout;

  /// No description provided for @dialogAboutChangelog.
  ///
  /// In en, this message translates to:
  /// **'Changes in each version (CHANGELOG)'**
  String get dialogAboutChangelog;

  /// No description provided for @dialogAboutLegalese.
  ///
  /// In en, this message translates to:
  /// **'© 2026 RealEarthling'**
  String get dialogAboutLegalese;

  /// No description provided for @dialogAboutReadme.
  ///
  /// In en, this message translates to:
  /// **'Description of the features (README)'**
  String get dialogAboutReadme;

  /// No description provided for @dialogAboutText.
  ///
  /// In en, this message translates to:
  /// **'A feature-rich time display app for nerds and amateur astronomers. Displays (not only) the current time in civil, technical and astronomical time systems, and a few curiosities.'**
  String get dialogAboutText;

  /// No description provided for @fuzzyDayPartAfternoon.
  ///
  /// In en, this message translates to:
  /// **'afternoon'**
  String get fuzzyDayPartAfternoon;

  /// No description provided for @fuzzyDayPartDeepNight.
  ///
  /// In en, this message translates to:
  /// **'deep night'**
  String get fuzzyDayPartDeepNight;

  /// No description provided for @fuzzyDayPartEarlyAfternoon.
  ///
  /// In en, this message translates to:
  /// **'early afternoon'**
  String get fuzzyDayPartEarlyAfternoon;

  /// No description provided for @fuzzyDayPartEarlyEvening.
  ///
  /// In en, this message translates to:
  /// **'early evening'**
  String get fuzzyDayPartEarlyEvening;

  /// No description provided for @fuzzyDayPartEarlyMorning.
  ///
  /// In en, this message translates to:
  /// **'early morning'**
  String get fuzzyDayPartEarlyMorning;

  /// No description provided for @fuzzyDayPartEvening.
  ///
  /// In en, this message translates to:
  /// **'evening'**
  String get fuzzyDayPartEvening;

  /// No description provided for @fuzzyDayPartLateAfternoon.
  ///
  /// In en, this message translates to:
  /// **'late afternoon'**
  String get fuzzyDayPartLateAfternoon;

  /// No description provided for @fuzzyDayPartLateMorning.
  ///
  /// In en, this message translates to:
  /// **'late morning'**
  String get fuzzyDayPartLateMorning;

  /// No description provided for @fuzzyDayPartMorning.
  ///
  /// In en, this message translates to:
  /// **'morning'**
  String get fuzzyDayPartMorning;

  /// No description provided for @fuzzyDayPartNight.
  ///
  /// In en, this message translates to:
  /// **'night'**
  String get fuzzyDayPartNight;

  /// No description provided for @fuzzyDayPartNoon.
  ///
  /// In en, this message translates to:
  /// **'midday'**
  String get fuzzyDayPartNoon;

  /// No description provided for @fuzzyLevelDayOrNight.
  ///
  /// In en, this message translates to:
  /// **'Day or night'**
  String get fuzzyLevelDayOrNight;

  /// No description provided for @fuzzyLevelEarlyOrLate.
  ///
  /// In en, this message translates to:
  /// **'Early or late'**
  String get fuzzyLevelEarlyOrLate;

  /// No description provided for @fuzzyLevelFiveMinutes.
  ///
  /// In en, this message translates to:
  /// **'Five minutes'**
  String get fuzzyLevelFiveMinutes;

  /// No description provided for @fuzzyLevelMinute.
  ///
  /// In en, this message translates to:
  /// **'Minute'**
  String get fuzzyLevelMinute;

  /// No description provided for @fuzzyLevelPartOfDay.
  ///
  /// In en, this message translates to:
  /// **'Part of day'**
  String get fuzzyLevelPartOfDay;

  /// No description provided for @fuzzyLevelQuarterHour.
  ///
  /// In en, this message translates to:
  /// **'Quarter hour'**
  String get fuzzyLevelQuarterHour;

  /// No description provided for @fuzzyWordDay.
  ///
  /// In en, this message translates to:
  /// **'day'**
  String get fuzzyWordDay;

  /// No description provided for @fuzzyWordHalf.
  ///
  /// In en, this message translates to:
  /// **'half past'**
  String get fuzzyWordHalf;

  /// No description provided for @fuzzyWordMinutes.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get fuzzyWordMinutes;

  /// No description provided for @fuzzyWordNight.
  ///
  /// In en, this message translates to:
  /// **'night'**
  String get fuzzyWordNight;

  /// No description provided for @fuzzyWordOClock.
  ///
  /// In en, this message translates to:
  /// **'o\'clock'**
  String get fuzzyWordOClock;

  /// No description provided for @fuzzyWordOneMinute.
  ///
  /// In en, this message translates to:
  /// **'one minute'**
  String get fuzzyWordOneMinute;

  /// No description provided for @fuzzyWordPast.
  ///
  /// In en, this message translates to:
  /// **'past'**
  String get fuzzyWordPast;

  /// No description provided for @fuzzyWordQuarter.
  ///
  /// In en, this message translates to:
  /// **'quarter'**
  String get fuzzyWordQuarter;

  /// No description provided for @fuzzyWordTo.
  ///
  /// In en, this message translates to:
  /// **'to'**
  String get fuzzyWordTo;

  /// No description provided for @hintAboutThisValue.
  ///
  /// In en, this message translates to:
  /// **'About this value'**
  String get hintAboutThisValue;

  /// No description provided for @hintAddDivider.
  ///
  /// In en, this message translates to:
  /// **'Add divider'**
  String get hintAddDivider;

  /// No description provided for @hintAddSectionHeader.
  ///
  /// In en, this message translates to:
  /// **'Add section header'**
  String get hintAddSectionHeader;

  /// No description provided for @hintAddTab.
  ///
  /// In en, this message translates to:
  /// **'Add tab'**
  String get hintAddTab;

  /// No description provided for @hintAddValue.
  ///
  /// In en, this message translates to:
  /// **'Add value'**
  String get hintAddValue;

  /// No description provided for @hintBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get hintBack;

  /// No description provided for @hintCopyToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copy · Hold longer for value only, no label'**
  String get hintCopyToClipboard;

  /// No description provided for @hintDeselect.
  ///
  /// In en, this message translates to:
  /// **'Deselect'**
  String get hintDeselect;

  /// No description provided for @hintDeselectAll.
  ///
  /// In en, this message translates to:
  /// **'Deselect all'**
  String get hintDeselectAll;

  /// No description provided for @hintDoneEditing.
  ///
  /// In en, this message translates to:
  /// **'Done editing'**
  String get hintDoneEditing;

  /// No description provided for @hintDstStatusIndicatorActive.
  ///
  /// In en, this message translates to:
  /// **'Value shows summer/daylight-saving time (DST)'**
  String get hintDstStatusIndicatorActive;

  /// No description provided for @hintDstStatusIndicatorInactive.
  ///
  /// In en, this message translates to:
  /// **'Value shows standard time (DST inactive)'**
  String get hintDstStatusIndicatorInactive;

  /// No description provided for @hintEditLayout.
  ///
  /// In en, this message translates to:
  /// **'Edit layout'**
  String get hintEditLayout;

  /// No description provided for @hintEditSectionHeader.
  ///
  /// In en, this message translates to:
  /// **'Edit section header'**
  String get hintEditSectionHeader;

  /// No description provided for @hintEditTimeValue.
  ///
  /// In en, this message translates to:
  /// **'Edit time value'**
  String get hintEditTimeValue;

  /// No description provided for @hintFocusScreenColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get hintFocusScreenColor;

  /// No description provided for @hintFocusScreenColorDayQuarter.
  ///
  /// In en, this message translates to:
  /// **'Changes with the quarter of the day'**
  String get hintFocusScreenColorDayQuarter;

  /// No description provided for @hintFocusScreenColorRandom.
  ///
  /// In en, this message translates to:
  /// **'A different color at every start'**
  String get hintFocusScreenColorRandom;

  /// No description provided for @hintFocusScreenDetailsOff.
  ///
  /// In en, this message translates to:
  /// **'Hide details line'**
  String get hintFocusScreenDetailsOff;

  /// No description provided for @hintFocusScreenDetailsOn.
  ///
  /// In en, this message translates to:
  /// **'Show details line'**
  String get hintFocusScreenDetailsOn;

  /// No description provided for @hintFocusScreenExit.
  ///
  /// In en, this message translates to:
  /// **'Double-tap to exit'**
  String get hintFocusScreenExit;

  /// No description provided for @hintFocusScreenOpen.
  ///
  /// In en, this message translates to:
  /// **'Double-tap to switch to focus screen'**
  String get hintFocusScreenOpen;

  /// No description provided for @hintFocusScreenToggleDecimalsOff.
  ///
  /// In en, this message translates to:
  /// **'Hold to suppress decimals'**
  String get hintFocusScreenToggleDecimalsOff;

  /// No description provided for @hintFocusScreenToggleDecimalsOn.
  ///
  /// In en, this message translates to:
  /// **'Hold to display decimals'**
  String get hintFocusScreenToggleDecimalsOn;

  /// No description provided for @hintFocusScreenToggleSecondsOff.
  ///
  /// In en, this message translates to:
  /// **'Hold to suppress seconds'**
  String get hintFocusScreenToggleSecondsOff;

  /// No description provided for @hintFocusScreenToggleSecondsOn.
  ///
  /// In en, this message translates to:
  /// **'Hold to display seconds'**
  String get hintFocusScreenToggleSecondsOn;

  /// No description provided for @hintHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get hintHelp;

  /// No description provided for @hintMatchAlsoCity.
  ///
  /// In en, this message translates to:
  /// **'Same time zone as {name}'**
  String hintMatchAlsoCity(String name);

  /// No description provided for @hintMatchAlsoCountry.
  ///
  /// In en, this message translates to:
  /// **'Time zone also used in {name}'**
  String hintMatchAlsoCountry(String name);

  /// No description provided for @hintPinnedIndicator.
  ///
  /// In en, this message translates to:
  /// **'Automatic clock change disabled'**
  String get hintPinnedIndicator;

  /// No description provided for @hintPixelShiftOff.
  ///
  /// In en, this message translates to:
  /// **'Burn-in protection off – tap to enable'**
  String get hintPixelShiftOff;

  /// No description provided for @hintPixelShiftOn.
  ///
  /// In en, this message translates to:
  /// **'Burn-in protection on – tap to disable'**
  String get hintPixelShiftOn;

  /// No description provided for @hintRemoveSelected.
  ///
  /// In en, this message translates to:
  /// **'Remove selected'**
  String get hintRemoveSelected;

  /// No description provided for @hintResetToDefaults.
  ///
  /// In en, this message translates to:
  /// **'Reset to defaults'**
  String get hintResetToDefaults;

  /// No description provided for @hintSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get hintSelect;

  /// No description provided for @hintSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get hintSelectAll;

  /// No description provided for @hintSelectTimezone.
  ///
  /// In en, this message translates to:
  /// **'Select timezone'**
  String get hintSelectTimezone;

  /// No description provided for @hintSelectValueType.
  ///
  /// In en, this message translates to:
  /// **'Select value type'**
  String get hintSelectValueType;

  /// No description provided for @hintTimeShiftFuture.
  ///
  /// In en, this message translates to:
  /// **'into the future'**
  String get hintTimeShiftFuture;

  /// No description provided for @hintTimeShiftIndicator.
  ///
  /// In en, this message translates to:
  /// **'Time Shift {period} · system date: {date}'**
  String hintTimeShiftIndicator(String date, String period);

  /// No description provided for @hintTimeShiftIndicatorTap.
  ///
  /// In en, this message translates to:
  /// **'Tap to change or reset'**
  String get hintTimeShiftIndicatorTap;

  /// No description provided for @hintTimeShiftPast.
  ///
  /// In en, this message translates to:
  /// **'into the past'**
  String get hintTimeShiftPast;

  /// No description provided for @hintTimeShiftPlaceIndicator.
  ///
  /// In en, this message translates to:
  /// **'Local time zone: {zone} (system: {systemZone})'**
  String hintTimeShiftPlaceIndicator(String zone, String systemZone);

  /// No description provided for @hintTimezoneSearch.
  ///
  /// In en, this message translates to:
  /// **'City, country, zone or offset (e.g. UTC+5:30)'**
  String get hintTimezoneSearch;

  /// No description provided for @hintZoneIndicator.
  ///
  /// In en, this message translates to:
  /// **'Timezone-dependent value'**
  String get hintZoneIndicator;

  /// No description provided for @infoLeapSeconds.
  ///
  /// In en, this message translates to:
  /// **'UTC occasionally got a leap second added to follow the Earth\'s slowing rotation, 27 since 1972, the last one at the end of 2016. In October 2026, the *General Conference on Weights and Measures* decided to stop adding them from 2027.'**
  String get infoLeapSeconds;

  /// No description provided for @infoLinkAnalogClock24h.
  ///
  /// In en, this message translates to:
  /// **'https://en.wikipedia.org/wiki/24-hour_analog_dial'**
  String get infoLinkAnalogClock24h;

  /// No description provided for @infoLinkBinaryClockBcd.
  ///
  /// In en, this message translates to:
  /// **'https://en.wikipedia.org/wiki/Binary_clock'**
  String get infoLinkBinaryClockBcd;

  /// No description provided for @infoLinkBinaryClockColumns.
  ///
  /// In en, this message translates to:
  /// **'https://en.wikipedia.org/wiki/Binary_clock'**
  String get infoLinkBinaryClockColumns;

  /// No description provided for @infoLinkBinaryClockString.
  ///
  /// In en, this message translates to:
  /// **'https://en.wikipedia.org/wiki/Binary_clock'**
  String get infoLinkBinaryClockString;

  /// No description provided for @infoLinkCcsdsJulianDate.
  ///
  /// In en, this message translates to:
  /// **'https://en.wikipedia.org/wiki/Julian_day#Variants'**
  String get infoLinkCcsdsJulianDate;

  /// No description provided for @infoLinkCnesJulianDate.
  ///
  /// In en, this message translates to:
  /// **'https://en.wikipedia.org/wiki/Julian_day#Variants'**
  String get infoLinkCnesJulianDate;

  /// No description provided for @infoLinkDecimalTime.
  ///
  /// In en, this message translates to:
  /// **'https://en.wikipedia.org/wiki/Decimal_time'**
  String get infoLinkDecimalTime;

  /// No description provided for @infoLinkDoomsdayClock.
  ///
  /// In en, this message translates to:
  /// **'https://thebulletin.org/doomsday-clock/'**
  String get infoLinkDoomsdayClock;

  /// No description provided for @infoLinkDublinJulianDate.
  ///
  /// In en, this message translates to:
  /// **'https://en.wikipedia.org/wiki/Julian_day#Variants'**
  String get infoLinkDublinJulianDate;

  /// No description provided for @infoLinkGmst.
  ///
  /// In en, this message translates to:
  /// **'https://en.wikipedia.org/wiki/Sidereal_time'**
  String get infoLinkGmst;

  /// No description provided for @infoLinkGps.
  ///
  /// In en, this message translates to:
  /// **'https://en.wikipedia.org/wiki/GPS_time#Timekeeping'**
  String get infoLinkGps;

  /// No description provided for @infoLinkJulianDate.
  ///
  /// In en, this message translates to:
  /// **'https://en.wikipedia.org/wiki/Julian_day'**
  String get infoLinkJulianDate;

  /// No description provided for @infoLinkLeapSeconds.
  ///
  /// In en, this message translates to:
  /// **'https://en.wikipedia.org/wiki/Leap_second'**
  String get infoLinkLeapSeconds;

  /// No description provided for @infoLinkLmst.
  ///
  /// In en, this message translates to:
  /// **'https://en.wikipedia.org/wiki/Sidereal_time'**
  String get infoLinkLmst;

  /// No description provided for @infoLinkModifiedJulianDate.
  ///
  /// In en, this message translates to:
  /// **'https://en.wikipedia.org/wiki/Julian_day#Variants'**
  String get infoLinkModifiedJulianDate;

  /// No description provided for @infoLinkModifiedJulianDate2000.
  ///
  /// In en, this message translates to:
  /// **'https://en.wikipedia.org/wiki/Julian_day#Variants'**
  String get infoLinkModifiedJulianDate2000;

  /// No description provided for @infoLinkNewEarthTime.
  ///
  /// In en, this message translates to:
  /// **'https://en.wikipedia.org/wiki/New_Earth_Time'**
  String get infoLinkNewEarthTime;

  /// No description provided for @infoLinkReducedJulianDate.
  ///
  /// In en, this message translates to:
  /// **'https://en.wikipedia.org/wiki/Julian_day#Variants'**
  String get infoLinkReducedJulianDate;

  /// No description provided for @infoLinkRomanNumeralsTime.
  ///
  /// In en, this message translates to:
  /// **'https://en.wikipedia.org/wiki/Roman_numerals'**
  String get infoLinkRomanNumeralsTime;

  /// No description provided for @infoLinkSevenSegmentClock.
  ///
  /// In en, this message translates to:
  /// **'https://en.wikipedia.org/wiki/Segment_display#Seven-segment_display'**
  String get infoLinkSevenSegmentClock;

  /// No description provided for @infoLinkSwatchBeats.
  ///
  /// In en, this message translates to:
  /// **'https://en.wikipedia.org/wiki/Swatch_Internet_Time'**
  String get infoLinkSwatchBeats;

  /// No description provided for @infoLinkTai.
  ///
  /// In en, this message translates to:
  /// **'https://en.wikipedia.org/wiki/International_Atomic_Time'**
  String get infoLinkTai;

  /// No description provided for @infoLinkUnixSeconds.
  ///
  /// In en, this message translates to:
  /// **'https://en.wikipedia.org/wiki/Unix_time'**
  String get infoLinkUnixSeconds;

  /// No description provided for @infoOptionDecimals.
  ///
  /// In en, this message translates to:
  /// **'The decimals can be hidden, globally per value type in Settings, or for this value in edit mode. Hidden decimals are cut off, not rounded.'**
  String get infoOptionDecimals;

  /// No description provided for @infoOptionDetailsAngle.
  ///
  /// In en, this message translates to:
  /// **'The detail line below the value line shows the same angle in degrees. It can be hidden for this value in edit mode.'**
  String get infoOptionDetailsAngle;

  /// No description provided for @infoOptionDetailsDate.
  ///
  /// In en, this message translates to:
  /// **'The detail line below the value line shows the ISO week number (weeks start on Monday, week 1 contains the first Thursday) and the day of the year. It can be hidden globally or for this value.'**
  String get infoOptionDetailsDate;

  /// No description provided for @infoOptionDetailsZone.
  ///
  /// In en, this message translates to:
  /// **'The detail line below the value line can show either the time zone display (abbreviation and/or UTC offset), or a notice within 7 days before a clock change. The time zone display can be configured globally (a particular format, or hidden). It can also be hidden for this value only. The clock change notice is shown regardless.'**
  String get infoOptionDetailsZone;

  /// No description provided for @infoOptionFuzzyClockLevel.
  ///
  /// In en, this message translates to:
  /// **'The imprecision level can be set for each value in edit mode (default: *Five minutes*).\n*Day or night*, *Part of day* and *Early or late* fill a sector of a 24-hour dial; *Quarter hour* and *Five minutes* point the hour hand at the cell and mark the minutes with an arc.'**
  String get infoOptionFuzzyClockLevel;

  /// No description provided for @infoOptionFuzzyTimeLevel.
  ///
  /// In en, this message translates to:
  /// **'The imprecision level can be set for each value in edit mode (default: *Five minutes*).\nAt 14:27:\n*Day or night*: `day`\n*Part of day*: `afternoon`\n*Early or late*: `early afternoon`\n*Quarter hour*: `half past two`\n*Five minutes*: `twenty-five past two`\n*Minute*: `twenty-seven minutes past two`'**
  String get infoOptionFuzzyTimeLevel;

  /// No description provided for @infoOptionRemaining.
  ///
  /// In en, this message translates to:
  /// **'This value type can show what is left until the next midnight of its time zone instead of what has elapsed (edit mode: \"Show what is left of the day\").'**
  String get infoOptionRemaining;

  /// No description provided for @infoOptionSeconds.
  ///
  /// In en, this message translates to:
  /// **'The seconds can be hidden, globally per value type in Settings, or for this value in edit mode.'**
  String get infoOptionSeconds;

  /// No description provided for @infoRemainingDayMinute.
  ///
  /// In en, this message translates to:
  /// **'Remaining: from `1,440:00` at midnight down to `0:01`. On a day with a clock change it starts at `1,380:00` or `1,500:00` (Lord Howe: `1,410:00` or `1,470:00`; Troll: `1,320:00` or `1,560:00`).'**
  String get infoRemainingDayMinute;

  /// No description provided for @infoRemainingDayPercent.
  ///
  /// In en, this message translates to:
  /// **'Remaining: from `100.000` at midnight down to just above `0`. The notice from above regarding the real day length applies here as well.'**
  String get infoRemainingDayPercent;

  /// No description provided for @infoRemainingDaySecond.
  ///
  /// In en, this message translates to:
  /// **'Remaining: from `86,400` at midnight down to `1`. On a day with a clock change it starts at `82,800` or `90,000` (Lord Howe: `84,600` or `88,200`; Troll: `79,200` or `93,600`).'**
  String get infoRemainingDaySecond;

  /// No description provided for @infoRemainingDecimalTime.
  ///
  /// In en, this message translates to:
  /// **'Remaining: from `10ʰ00ᵐ00ˢ` at midnight down to `0ʰ00ᵐ01ˢ`; together with the elapsed time it always adds up to 10 decimal hours.'**
  String get infoRemainingDecimalTime;

  /// No description provided for @infoRemainingDoomsdayClock.
  ///
  /// In en, this message translates to:
  /// **'Remaining: the time to midnight as a duration, e.g. `00:01:25`.'**
  String get infoRemainingDoomsdayClock;

  /// No description provided for @infoRemainingNewEarthTime.
  ///
  /// In en, this message translates to:
  /// **'Remaining: from `360°` at midnight UTC down to just above `0°`.'**
  String get infoRemainingNewEarthTime;

  /// No description provided for @infoRemainingSwatchBeats.
  ///
  /// In en, this message translates to:
  /// **'Remaining: from `1,000` at midnight BMT down to just above `0`, without the `@` that marks a moment.'**
  String get infoRemainingSwatchBeats;

  /// No description provided for @infoRemainingTime.
  ///
  /// In en, this message translates to:
  /// **'Remaining: a duration without AM/PM, from `24:00:00` at midnight down to `00:00:01`; on a day with a clock change `23:00:00` or `25:00:00` (Lord Howe: `23:30:00` or `24:30:00`; Troll: `22:00:00` or `26:00:00`).'**
  String get infoRemainingTime;

  /// No description provided for @infoTextAnalogClock12h.
  ///
  /// In en, this message translates to:
  /// **'The current time in the selected time zone as an analog clock with a 12-hour face.\nThe hour hand turns twice a day; from noon on, \"+12\" appears below the 12.'**
  String get infoTextAnalogClock12h;

  /// No description provided for @infoTextAnalogClock24h.
  ///
  /// In en, this message translates to:
  /// **'The current time in the selected time zone as an analog clock with a 24-hour face.\nThe hour hand turns once a day. Minutes and seconds are read on the outer scale, hours on the inner one.'**
  String get infoTextAnalogClock24h;

  /// No description provided for @infoTextBinaryClockBcd.
  ///
  /// In en, this message translates to:
  /// **'Hours, minutes and seconds of the selected time zone as on a wall clock (24 hours of 60 minutes of 60 seconds), each decimal digit in binary (BCD, binary-coded decimal) in its own column of circles.\nLit circles stand for `1`, unlit circles for `0`. The bottom circle is worth 2^0 = 1, above it 2^1 = 2, 2^2 = 4 etc.; a digit is the sum of its lit circles. Tens digits need 2 or 3 bits, units digits 4.'**
  String get infoTextBinaryClockBcd;

  /// No description provided for @infoTextBinaryClockColumns.
  ///
  /// In en, this message translates to:
  /// **'Hours, minutes and seconds of the selected time zone as on a wall clock (24 hours of 60 minutes of 60 seconds), each as one binary number in its own column of circles (5 bits for hours, 6 for minutes and seconds).\nLit circles stand for `1`, unlit circles for `0`. The bottom circle is worth 2^0 = 1, above it 2^1 = 2, 2^2 = 4 etc.; a number is the sum of its lit circles.'**
  String get infoTextBinaryClockColumns;

  /// No description provided for @infoTextBinaryClockString.
  ///
  /// In en, this message translates to:
  /// **'Hours, minutes and seconds of the selected time zone as on a wall clock (24 hours of 60 minutes of 60 seconds), each written as a binary number with 5, 6 and 6 digits.\nThe rightmost digit of a number is worth 2^0 = 1, to its left 2^1 = 2, 2^2 = 4 etc. Example: `10110:110000:010111` is 22:48:23.'**
  String get infoTextBinaryClockString;

  /// No description provided for @infoTextCcsdsJulianDate.
  ///
  /// In en, this message translates to:
  /// **'CCSDS Julian Date (CCSDS JD) = JD − 2,436,204.5 (epoch: `1958-01-01 00:00:00 UT`).\nIntroduced by the *Consultative Committee for Space Data Systems (CCSDS)* for standardized spacecraft time codes, using 1958 as the historical reference date of International Atomic Time (TAI).'**
  String get infoTextCcsdsJulianDate;

  /// No description provided for @infoTextCnesJulianDate.
  ///
  /// In en, this message translates to:
  /// **'CNES Julian Date (CNES JD) = JD − 2,433,282.5 (epoch: `1950-01-01 00:00:00 UT`).\nIntroduced by the French space agency *CNES* as a compact day count for spaceflight calculations, using the beginning of 1950 as its reference epoch.'**
  String get infoTextCnesJulianDate;

  /// No description provided for @infoTextDate.
  ///
  /// In en, this message translates to:
  /// **'The current calendar date in the selected time zone.'**
  String get infoTextDate;

  /// No description provided for @infoTextDateTime.
  ///
  /// In en, this message translates to:
  /// **'The current date and time in the selected time zone, combined in one value.\nUseful e.g. for world clock tabs and copying a complete timestamp to the clipboard.'**
  String get infoTextDateTime;

  /// No description provided for @infoTextDayMinute.
  ///
  /// In en, this message translates to:
  /// **'Minutes elapsed since midnight in the selected time zone, from `0` to `1,439`.\nOn a day with a clock change the last minute is `1,379` or `1,499` (Lord Howe: `1,409` or `1,469`; Troll: `1,319` or `1,559`).'**
  String get infoTextDayMinute;

  /// No description provided for @infoTextDayPercent.
  ///
  /// In en, this message translates to:
  /// **'Percentage of the day elapsed in the selected time zone, from `0` to just under `100`.\nIt relates to the real length of the day: on a day with a clock change that is 23 or 25 hours (Lord Howe: 23.5 or 24.5; Troll: 22 or 26), not 24.'**
  String get infoTextDayPercent;

  /// No description provided for @infoTextDaySecond.
  ///
  /// In en, this message translates to:
  /// **'Seconds elapsed since midnight in the selected time zone, from `0` to `86,399`.\nOn a day with a clock change the last second is `82,799` or `89,999` (Lord Howe: `84,599` or `88,199`; Troll: `79,199` or `93,599`).'**
  String get infoTextDaySecond;

  /// No description provided for @infoTextDecimalTime.
  ///
  /// In en, this message translates to:
  /// **'Decimal time, briefly in use in France in the 1790s, divides the day into 10 decimal hours of 100 decimal minutes of 100 decimal seconds, from `0ʰ00ᵐ00ˢ` to `9ʰ99ᵐ99ˢ`.\nOn a normal day a decimal second lasts 0.864 s; on a day with a clock change the decimal day stretches or shrinks with the real day.'**
  String get infoTextDecimalTime;

  /// No description provided for @infoTextDoomsdayClock.
  ///
  /// In en, this message translates to:
  /// **'The Doomsday Clock is a symbol of how close humanity is to self-destruction, set by the *Bulletin of the Atomic Scientists* since 1947.\nEpoch shows the setting as a time of day; latest: `23:58:35`, i.e. `85` seconds to midnight (January 2026). With Time Shift, historical settings are shown.'**
  String get infoTextDoomsdayClock;

  /// No description provided for @infoTextDublinJulianDate.
  ///
  /// In en, this message translates to:
  /// **'Dublin Julian Date (DJD) = JD − 2,415,020 (epoch: `1899-12-31 12:00:00 UT`).\nDefined by the *International Astronomical Union (IAU)* in 1955 at its Dublin meeting as a convenient day count for astronomical calculations.'**
  String get infoTextDublinJulianDate;

  /// No description provided for @infoTextFuzzyClock.
  ///
  /// In en, this message translates to:
  /// **'The current time in the selected time zone, as a deliberately imprecise clock that shows the same fuzzy time as the *Fuzzy time* value.\nUp to *Early or late* there is no hand, only the filled part of the day. The hour hand of the finer levels points at the middle of the cell, not at the exact time. There are no seconds, and the minute level is left to the analog clocks.'**
  String get infoTextFuzzyClock;

  /// No description provided for @infoTextFuzzyTime.
  ///
  /// In en, this message translates to:
  /// **'The current time in the selected time zone the way people say it, deliberately imprecise: from just `day` or `night` to `twenty-seven minutes past two`.\nIt always uses the 12-hour dial, whatever the time format, and shows no seconds. Noon and midnight are both `twelve` unless a part of the day is shown. Parts of the day have fixed boundaries, the same in every language: daytime is 06:00 to 22:00.'**
  String get infoTextFuzzyTime;

  /// No description provided for @infoTextGmst.
  ///
  /// In en, this message translates to:
  /// **'Greenwich Mean Sidereal Time (GMST) – the hour angle of the vernal equinox at Greenwich, i.e. which part of the sky is overhead there.\nA sidereal day lasts 23 h 56 min 4.09 s, almost 4 minutes less than a solar day, so GMST gains about 3 min 56 s per day on the clock and runs through one more day than the clock over a year.'**
  String get infoTextGmst;

  /// No description provided for @infoTextGps.
  ///
  /// In en, this message translates to:
  /// **'GPS time counts seconds since `1980-01-06 00:00:00 UTC` without any leap seconds.\nIt matched UTC at the start; UTC has since added 18 leap seconds, so GPS time is 18 s ahead of UTC and 19 s behind TAI.'**
  String get infoTextGps;

  /// No description provided for @infoTextHexadecimalTime.
  ///
  /// In en, this message translates to:
  /// **'Seconds elapsed since midnight in the selected time zone, shown in base 16 (hexadecimal) and grouped in pairs from the right: from `0_00_00` to `1_51_7F` on a normal day.\nA day with a clock change ends earlier or later.'**
  String get infoTextHexadecimalTime;

  /// No description provided for @infoTextJulianDate.
  ///
  /// In en, this message translates to:
  /// **'Julian Date (JD) counts days since noon on January 1, 4713 BC in the proleptic Julian calendar (epoch: `-4712-01-01 12:00:00 UT`).\nThe standard time reference in astronomy for calculating intervals between events. A JD is the Julian day number plus the fraction of a day since the preceding noon UT; at midnight UT it therefore ends in .5.'**
  String get infoTextJulianDate;

  /// No description provided for @infoTextLmst.
  ///
  /// In en, this message translates to:
  /// **'Local Mean Sidereal Time (LMST) – the hour angle of the vernal equinox at your location: GMST plus your longitude (15° = 1 hour).'**
  String get infoTextLmst;

  /// No description provided for @infoTextModifiedJulianDate.
  ///
  /// In en, this message translates to:
  /// **'Modified Julian Date (MJD) = JD − 2,400,000.5 (epoch: `1858-11-17 00:00:00 UT`).\nStarts at midnight rather than noon, and has smaller numbers. Introduced by the *Smithsonian Astrophysical Observatory* in 1957 for satellite tracking, including the orbit of Sputnik.'**
  String get infoTextModifiedJulianDate;

  /// No description provided for @infoTextModifiedJulianDate2000.
  ///
  /// In en, this message translates to:
  /// **'Modified Julian Date 2000 (MJD2000) = JD − 2,451,544.5 or MJD − 51,544 (epoch: `2000-01-01 00:00:00 UTC`).\nUsed in geodesy, geophysics, and spaceflight to simplify calculations with smaller numbers by shifting the reference to the beginning of the year 2000.'**
  String get infoTextModifiedJulianDate2000;

  /// No description provided for @infoTextNewEarthTime.
  ///
  /// In en, this message translates to:
  /// **'New Earth Time (NET, 1999), also called degree time, splits the day into `360 degrees`: `0°` is midnight, `180°` noon; a degree lasts 4 minutes and is divided into 60 intervals of 4 seconds.\nThere are no time zones, the whole world shares the same degree time. It is based on UTC+0.'**
  String get infoTextNewEarthTime;

  /// No description provided for @infoTextOctalTime.
  ///
  /// In en, this message translates to:
  /// **'Seconds elapsed since midnight in the selected time zone, shown in base 8 (octal) with six digits: from `000000` to `250577` on a normal day.\nA day with a clock change ends earlier or later.'**
  String get infoTextOctalTime;

  /// No description provided for @infoTextReducedJulianDate.
  ///
  /// In en, this message translates to:
  /// **'Reduced Julian Date (RJD) = JD − 2,400,000 (epoch: `1858-11-16 12:00:00 UT`).\nA simple reduction of the Julian Date used mainly in astronomy to make the numbers shorter, while retaining the original noon-based start of the Julian day.'**
  String get infoTextReducedJulianDate;

  /// No description provided for @infoTextRomanNumeralsTime.
  ///
  /// In en, this message translates to:
  /// **'The current time in the selected time zone, shown in Roman numerals.\nRoman numerals have no zero, so, as medieval scholars did, `N` for *nulla* (Latin for \'none\') stands in for it.'**
  String get infoTextRomanNumeralsTime;

  /// No description provided for @infoTextSevenSegmentClock.
  ///
  /// In en, this message translates to:
  /// **'The current time in the selected time zone in alarm clock design.'**
  String get infoTextSevenSegmentClock;

  /// No description provided for @infoTextSwatchBeats.
  ///
  /// In en, this message translates to:
  /// **'Swatch Internet Time (1998) divides the day into 1000 .beats of 86.4 seconds each, from `@0` to `@999`.\nThere are no time zones, the whole world shares the same .beat time. It is based on UTC+1, which Swatch calls Biel Mean Time (BMT).'**
  String get infoTextSwatchBeats;

  /// No description provided for @infoTextTai.
  ///
  /// In en, this message translates to:
  /// **'International Atomic Time (TAI, French: *Temps Atomique International*) is a continuous scale without leap seconds.\nAtomic clocks just keep ticking, and it is UTC that gets adjusted, so TAI is 37 s ahead of UTC. Epoch shows TAI the way Unix time counts (seconds since `1970-01-01 00:00:00 UTC`), i.e. Unix time plus 37.'**
  String get infoTextTai;

  /// No description provided for @infoTextTime.
  ///
  /// In en, this message translates to:
  /// **'The current time in the selected time zone.'**
  String get infoTextTime;

  /// No description provided for @infoTextUnixSeconds.
  ///
  /// In en, this message translates to:
  /// **'Seconds since the Unix epoch, `1970-01-01 00:00:00 UTC`.\nUnix time counts every day as exactly 86,400 seconds and ignores leap seconds. A signed 32-bit counter overflows on 2038-01-19 at 03:14:07 UTC (the \"Year 2038 problem\"); Time Shift stops there, too.'**
  String get infoTextUnixSeconds;

  /// No description provided for @infoZone.
  ///
  /// In en, this message translates to:
  /// **'Time zone of this value: `{zone}`'**
  String infoZone(String zone);

  /// No description provided for @labelDay.
  ///
  /// In en, this message translates to:
  /// **'DD'**
  String get labelDay;

  /// No description provided for @labelDefaultState.
  ///
  /// In en, this message translates to:
  /// **'Default: {state}'**
  String labelDefaultState(String state);

  /// No description provided for @labelDstChangeInDays.
  ///
  /// In en, this message translates to:
  /// **'in {days} {days, plural, one{day} other{days}}'**
  String labelDstChangeInDays(int days);

  /// No description provided for @labelDstChangeToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get labelDstChangeToday;

  /// No description provided for @labelDstChangeTomorrow.
  ///
  /// In en, this message translates to:
  /// **'tomorrow'**
  String get labelDstChangeTomorrow;

  /// No description provided for @labelFuzzyTimePrecision.
  ///
  /// In en, this message translates to:
  /// **'Imprecision'**
  String get labelFuzzyTimePrecision;

  /// No description provided for @labelHours.
  ///
  /// In en, this message translates to:
  /// **'HH'**
  String get labelHours;

  /// No description provided for @labelInfoDisplayOptions.
  ///
  /// In en, this message translates to:
  /// **'Display options'**
  String get labelInfoDisplayOptions;

  /// No description provided for @labelLocal.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get labelLocal;

  /// No description provided for @labelLongitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude (negative = West)'**
  String get labelLongitude;

  /// No description provided for @labelMinutes.
  ///
  /// In en, this message translates to:
  /// **'mm'**
  String get labelMinutes;

  /// No description provided for @labelMonth.
  ///
  /// In en, this message translates to:
  /// **'MM'**
  String get labelMonth;

  /// No description provided for @labelNewLabel.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get labelNewLabel;

  /// No description provided for @labelNewSectionName.
  ///
  /// In en, this message translates to:
  /// **'Section name'**
  String get labelNewSectionName;

  /// No description provided for @labelNewTabName.
  ///
  /// In en, this message translates to:
  /// **'Tab name'**
  String get labelNewTabName;

  /// No description provided for @labelNextClockChanges.
  ///
  /// In en, this message translates to:
  /// **'Next clock changes'**
  String get labelNextClockChanges;

  /// No description provided for @labelRemaining.
  ///
  /// In en, this message translates to:
  /// **'remaining'**
  String get labelRemaining;

  /// No description provided for @labelSeconds.
  ///
  /// In en, this message translates to:
  /// **'ss'**
  String get labelSeconds;

  /// No description provided for @labelShowDecimals.
  ///
  /// In en, this message translates to:
  /// **'Show decimals'**
  String get labelShowDecimals;

  /// No description provided for @labelShowDetails.
  ///
  /// In en, this message translates to:
  /// **'Show details line'**
  String get labelShowDetails;

  /// No description provided for @labelShowRemaining.
  ///
  /// In en, this message translates to:
  /// **'Show what is left of the day'**
  String get labelShowRemaining;

  /// No description provided for @labelShowSeconds.
  ///
  /// In en, this message translates to:
  /// **'Show seconds'**
  String get labelShowSeconds;

  /// No description provided for @labelYear.
  ///
  /// In en, this message translates to:
  /// **'YYYY'**
  String get labelYear;

  /// No description provided for @linkWiki.
  ///
  /// In en, this message translates to:
  /// **'Wiki'**
  String get linkWiki;

  /// No description provided for @messageCopiedValueOnly.
  ///
  /// In en, this message translates to:
  /// **'Copied value only: {label}'**
  String messageCopiedValueOnly(String label);

  /// No description provided for @messageCopiedWithLabel.
  ///
  /// In en, this message translates to:
  /// **'Copied with label: {label}\nHold the button longer to copy the value only.'**
  String messageCopiedWithLabel(String label);

  /// No description provided for @messageDuplicateValue.
  ///
  /// In en, this message translates to:
  /// **'\"{label}\" is shown twice. Change or remove one of the two values to finish editing. Clock change mode, remaining time of the day and precision of fuzzy time make values different; label, seconds and details line do not.'**
  String messageDuplicateValue(String label);

  /// No description provided for @messageEmptyTab.
  ///
  /// In en, this message translates to:
  /// **'Configurable tab.\nUse the edit mode to add values.'**
  String get messageEmptyTab;

  /// No description provided for @messageMaxValues.
  ///
  /// In en, this message translates to:
  /// **'Maximum of {count} values reached.'**
  String messageMaxValues(int count);

  /// No description provided for @messageMissingTabsRestored.
  ///
  /// In en, this message translates to:
  /// **'Some built-in tabs were missing from the loaded configuration and have been restored.'**
  String get messageMissingTabsRestored;

  /// No description provided for @messageNoTabsVisible.
  ///
  /// In en, this message translates to:
  /// **'All tabs are hidden.\nActivate a tab in Settings, or add a new one.'**
  String get messageNoTabsVisible;

  /// No description provided for @messageNoTimezone.
  ///
  /// In en, this message translates to:
  /// **'No matching timezone found'**
  String get messageNoTimezone;

  /// No description provided for @messagePatternNeedsHour.
  ///
  /// In en, this message translates to:
  /// **'Hour (H or HH) required'**
  String get messagePatternNeedsHour;

  /// No description provided for @messagePatternNeedsMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes (mm) required'**
  String get messagePatternNeedsMinutes;

  /// No description provided for @messagePatternNoToken.
  ///
  /// In en, this message translates to:
  /// **'At least one date token required'**
  String get messagePatternNoToken;

  /// No description provided for @messagePatternTooLong.
  ///
  /// In en, this message translates to:
  /// **'Too long: the result could exceed {maxLength} characters'**
  String messagePatternTooLong(int maxLength);

  /// No description provided for @messagePatternUnknownTokens.
  ///
  /// In en, this message translates to:
  /// **'Unknown: {tokens}'**
  String messagePatternUnknownTokens(String tokens);

  /// No description provided for @messageSettingsExported.
  ///
  /// In en, this message translates to:
  /// **'Settings exported'**
  String get messageSettingsExported;

  /// No description provided for @messageSettingsImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed – invalid file'**
  String get messageSettingsImportFailed;

  /// No description provided for @messageSettingsImported.
  ///
  /// In en, this message translates to:
  /// **'Settings imported'**
  String get messageSettingsImported;

  /// No description provided for @messageSettingsImportedIgnored.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Settings imported, 1 value ignored: {keys}} other{Settings imported, {count} values ignored: {keys}}}'**
  String messageSettingsImportedIgnored(int count, String keys);

  /// No description provided for @messageSettingsReset.
  ///
  /// In en, this message translates to:
  /// **'Settings reset to defaults'**
  String get messageSettingsReset;

  /// No description provided for @messageTabReactivated.
  ///
  /// In en, this message translates to:
  /// **'Tab reactivated – it may not match the default configuration anymore. Use \"{resetAction}\" on the tab if needed.'**
  String messageTabReactivated(String resetAction);

  /// No description provided for @pageSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get pageSettings;

  /// No description provided for @pageTimeShift.
  ///
  /// In en, this message translates to:
  /// **'Time Shift'**
  String get pageTimeShift;

  /// No description provided for @sectionAlternative.
  ///
  /// In en, this message translates to:
  /// **'Alternative Time Scales'**
  String get sectionAlternative;

  /// No description provided for @sectionAtomic.
  ///
  /// In en, this message translates to:
  /// **'Atomic Clock'**
  String get sectionAtomic;

  /// No description provided for @sectionDoomsdayClock.
  ///
  /// In en, this message translates to:
  /// **'Doomsday Clock'**
  String get sectionDoomsdayClock;

  /// No description provided for @sectionGps.
  ///
  /// In en, this message translates to:
  /// **'Global Positioning System'**
  String get sectionGps;

  /// No description provided for @sectionJulian.
  ///
  /// In en, this message translates to:
  /// **'Julian Date'**
  String get sectionJulian;

  /// No description provided for @sectionLocal.
  ///
  /// In en, this message translates to:
  /// **'Local Time'**
  String get sectionLocal;

  /// No description provided for @sectionNumberSystems.
  ///
  /// In en, this message translates to:
  /// **'Number Systems'**
  String get sectionNumberSystems;

  /// No description provided for @sectionOther.
  ///
  /// In en, this message translates to:
  /// **'Other Time Zones'**
  String get sectionOther;

  /// No description provided for @sectionSidereal.
  ///
  /// In en, this message translates to:
  /// **'Sidereal Time'**
  String get sectionSidereal;

  /// No description provided for @sectionUnix.
  ///
  /// In en, this message translates to:
  /// **'Unix Epoch'**
  String get sectionUnix;

  /// No description provided for @settingsCustomFormat.
  ///
  /// In en, this message translates to:
  /// **'Custom…'**
  String get settingsCustomFormat;

  /// No description provided for @settingsDateFormat.
  ///
  /// In en, this message translates to:
  /// **'Date format'**
  String get settingsDateFormat;

  /// No description provided for @settingsDateWithDetails.
  ///
  /// In en, this message translates to:
  /// **'Expanded date'**
  String get settingsDateWithDetails;

  /// No description provided for @settingsDateWithDetailsSub.
  ///
  /// In en, this message translates to:
  /// **'calendar week, day of the year'**
  String get settingsDateWithDetailsSub;

  /// No description provided for @settingsDayQuarterColor.
  ///
  /// In en, this message translates to:
  /// **'Day quarter color'**
  String get settingsDayQuarterColor;

  /// No description provided for @settingsDayQuarterColorSub1st.
  ///
  /// In en, this message translates to:
  /// **'1st red'**
  String get settingsDayQuarterColorSub1st;

  /// No description provided for @settingsDayQuarterColorSub2nd.
  ///
  /// In en, this message translates to:
  /// **'2nd cyan'**
  String get settingsDayQuarterColorSub2nd;

  /// No description provided for @settingsDayQuarterColorSub3rd.
  ///
  /// In en, this message translates to:
  /// **'3rd amber'**
  String get settingsDayQuarterColorSub3rd;

  /// No description provided for @settingsDayQuarterColorSub4th.
  ///
  /// In en, this message translates to:
  /// **'4th green'**
  String get settingsDayQuarterColorSub4th;

  /// No description provided for @settingsDstAlwaysOff.
  ///
  /// In en, this message translates to:
  /// **'Always standard time'**
  String get settingsDstAlwaysOff;

  /// No description provided for @settingsDstAlwaysOn.
  ///
  /// In en, this message translates to:
  /// **'Always summer time'**
  String get settingsDstAlwaysOn;

  /// No description provided for @settingsDstAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get settingsDstAuto;

  /// No description provided for @settingsDstMode.
  ///
  /// In en, this message translates to:
  /// **'Daylight saving time (DST)'**
  String get settingsDstMode;

  /// No description provided for @settingsExportImportReset.
  ///
  /// In en, this message translates to:
  /// **'Export, import and reset'**
  String get settingsExportImportReset;

  /// No description provided for @settingsHourFormat.
  ///
  /// In en, this message translates to:
  /// **'24-hour format'**
  String get settingsHourFormat;

  /// No description provided for @settingsHourFormatSub.
  ///
  /// In en, this message translates to:
  /// **'Off = 12-hour with AM/PM'**
  String get settingsHourFormatSub;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageTheme.
  ///
  /// In en, this message translates to:
  /// **'Language and theme'**
  String get settingsLanguageTheme;

  /// No description provided for @settingsLmst.
  ///
  /// In en, this message translates to:
  /// **'Local sidereal time'**
  String get settingsLmst;

  /// No description provided for @settingsLmstLongitudeAuto.
  ///
  /// In en, this message translates to:
  /// **'Use approximate location'**
  String get settingsLmstLongitudeAuto;

  /// No description provided for @settingsLmstLongitudeAutoSub.
  ///
  /// In en, this message translates to:
  /// **'One-time, without GPS, no tracking'**
  String get settingsLmstLongitudeAutoSub;

  /// No description provided for @settingsLmstLongitudeDetermineLocation.
  ///
  /// In en, this message translates to:
  /// **'Determine'**
  String get settingsLmstLongitudeDetermineLocation;

  /// No description provided for @settingsLmstLongitudeManual.
  ///
  /// In en, this message translates to:
  /// **'Manual longitude'**
  String get settingsLmstLongitudeManual;

  /// No description provided for @settingsLmstLongitudeManualSub.
  ///
  /// In en, this message translates to:
  /// **'Enter longitude in decimal degrees (DDD.DDDD)'**
  String get settingsLmstLongitudeManualSub;

  /// No description provided for @settingsLmstLongitudeNotYetDetermined.
  ///
  /// In en, this message translates to:
  /// **'Not yet determined'**
  String get settingsLmstLongitudeNotYetDetermined;

  /// No description provided for @settingsLmstLongitudeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Location unavailable – enable location access and grant permission to Epoch temporarily, or enter longitude manually'**
  String get settingsLmstLongitudeUnavailable;

  /// No description provided for @settingsLmstOff.
  ///
  /// In en, this message translates to:
  /// **'Do not show'**
  String get settingsLmstOff;

  /// No description provided for @settingsNightMode.
  ///
  /// In en, this message translates to:
  /// **'Night mode'**
  String get settingsNightMode;

  /// No description provided for @settingsNightModeClear.
  ///
  /// In en, this message translates to:
  /// **'Clear time window'**
  String get settingsNightModeClear;

  /// No description provided for @settingsNightModeHint.
  ///
  /// In en, this message translates to:
  /// **'Set start and end time to turn on'**
  String get settingsNightModeHint;

  /// No description provided for @settingsNightModeSub.
  ///
  /// In en, this message translates to:
  /// **'Replaces the theme within this time window'**
  String get settingsNightModeSub;

  /// No description provided for @settingsOff.
  ///
  /// In en, this message translates to:
  /// **'off'**
  String get settingsOff;

  /// No description provided for @settingsOn.
  ///
  /// In en, this message translates to:
  /// **'on'**
  String get settingsOn;

  /// No description provided for @settingsOptionalPart.
  ///
  /// In en, this message translates to:
  /// **'Seconds and decimals'**
  String get settingsOptionalPart;

  /// No description provided for @settingsOptionalPartAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get settingsOptionalPartAll;

  /// No description provided for @settingsOptionalPartSummary.
  ///
  /// In en, this message translates to:
  /// **'{hidden, plural, =0{All shown} other{{hidden} of {total} hidden}}'**
  String settingsOptionalPartSummary(int hidden, int total);

  /// No description provided for @settingsOptionalPartTimeNote.
  ///
  /// In en, this message translates to:
  /// **'Time and Date & Time follow the time format.'**
  String get settingsOptionalPartTimeNote;

  /// No description provided for @settingsPreferencesExport.
  ///
  /// In en, this message translates to:
  /// **'Export preferences'**
  String get settingsPreferencesExport;

  /// No description provided for @settingsPreferencesImport.
  ///
  /// In en, this message translates to:
  /// **'Import preferences'**
  String get settingsPreferencesImport;

  /// No description provided for @settingsPreferencesReset.
  ///
  /// In en, this message translates to:
  /// **'Reset preferences'**
  String get settingsPreferencesReset;

  /// No description provided for @settingsPreferencesResetBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Save backup before reset'**
  String get settingsPreferencesResetBackupTitle;

  /// No description provided for @settingsStartupFocusValue.
  ///
  /// In en, this message translates to:
  /// **'App start in Focus mode'**
  String get settingsStartupFocusValue;

  /// No description provided for @settingsStartupFocusValueClear.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get settingsStartupFocusValueClear;

  /// No description provided for @settingsStartupFocusValueNone.
  ///
  /// In en, this message translates to:
  /// **'Not set – app opens with active tab'**
  String get settingsStartupFocusValueNone;

  /// No description provided for @settingsTabVisibility.
  ///
  /// In en, this message translates to:
  /// **'Tab visibility'**
  String get settingsTabVisibility;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeNight.
  ///
  /// In en, this message translates to:
  /// **'Night (red)'**
  String get settingsThemeNight;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThousandsSep.
  ///
  /// In en, this message translates to:
  /// **'Thousands separator'**
  String get settingsThousandsSep;

  /// No description provided for @settingsThousandsSepSub.
  ///
  /// In en, this message translates to:
  /// **'e. g. 1,746,000 instead of 1746000'**
  String get settingsThousandsSepSub;

  /// No description provided for @settingsTimeFormat.
  ///
  /// In en, this message translates to:
  /// **'Time format'**
  String get settingsTimeFormat;

  /// No description provided for @settingsValueDisplay.
  ///
  /// In en, this message translates to:
  /// **'Value display'**
  String get settingsValueDisplay;

  /// No description provided for @settingsZoneDisplayMode.
  ///
  /// In en, this message translates to:
  /// **'Time zone display'**
  String get settingsZoneDisplayMode;

  /// No description provided for @settingsZoneDisplayModeAbbreviation.
  ///
  /// In en, this message translates to:
  /// **'Abbreviation\n  [CEST]'**
  String get settingsZoneDisplayModeAbbreviation;

  /// No description provided for @settingsZoneDisplayModeFull.
  ///
  /// In en, this message translates to:
  /// **'Abbreviation + offset\n  [CEST (UTC+02:00)]'**
  String get settingsZoneDisplayModeFull;

  /// No description provided for @settingsZoneDisplayModeHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get settingsZoneDisplayModeHidden;

  /// No description provided for @settingsZoneDisplayModeOffsetLong.
  ///
  /// In en, this message translates to:
  /// **'Offset Long\n  [UTC+02:00]'**
  String get settingsZoneDisplayModeOffsetLong;

  /// No description provided for @settingsZoneDisplayModeOffsetMini.
  ///
  /// In en, this message translates to:
  /// **'Offset Mini\n  [+2]'**
  String get settingsZoneDisplayModeOffsetMini;

  /// No description provided for @settingsZoneDisplayModeOffsetShort.
  ///
  /// In en, this message translates to:
  /// **'Offset Short\n  [+02:00]'**
  String get settingsZoneDisplayModeOffsetShort;

  /// No description provided for @settingsZoneDisplayModeSub.
  ///
  /// In en, this message translates to:
  /// **'abbreviation, UTC-offset'**
  String get settingsZoneDisplayModeSub;

  /// No description provided for @startupErrorCopied.
  ///
  /// In en, this message translates to:
  /// **'Details copied'**
  String get startupErrorCopied;

  /// No description provided for @startupErrorCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy details'**
  String get startupErrorCopy;

  /// No description provided for @startupErrorHint.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading the app. If possible, please report the details below on GitHub:'**
  String get startupErrorHint;

  /// No description provided for @startupErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Epoch could not start'**
  String get startupErrorTitle;

  /// No description provided for @tabAstronomical.
  ///
  /// In en, this message translates to:
  /// **'Astronomical'**
  String get tabAstronomical;

  /// No description provided for @tabCivil.
  ///
  /// In en, this message translates to:
  /// **'Civil'**
  String get tabCivil;

  /// No description provided for @tabCuriosities.
  ///
  /// In en, this message translates to:
  /// **'Curiosities'**
  String get tabCuriosities;

  /// No description provided for @tabTechnical.
  ///
  /// In en, this message translates to:
  /// **'Technical'**
  String get tabTechnical;

  /// No description provided for @timeShiftApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get timeShiftApply;

  /// No description provided for @timeShiftApplyReasonAlreadyApplied.
  ///
  /// In en, this message translates to:
  /// **'This Time Shift is already in effect'**
  String get timeShiftApplyReasonAlreadyApplied;

  /// No description provided for @timeShiftApplyReasonInvalid.
  ///
  /// In en, this message translates to:
  /// **'The number is not a valid value'**
  String get timeShiftApplyReasonInvalid;

  /// No description provided for @timeShiftApplyReasonMismatch.
  ///
  /// In en, this message translates to:
  /// **'The number and the date and time above do not match'**
  String get timeShiftApplyReasonMismatch;

  /// No description provided for @timeShiftApplyReasonNoChange.
  ///
  /// In en, this message translates to:
  /// **'Nothing to apply: date, time and zone match the system'**
  String get timeShiftApplyReasonNoChange;

  /// No description provided for @timeShiftDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get timeShiftDate;

  /// No description provided for @timeShiftFocusIndicator.
  ///
  /// In en, this message translates to:
  /// **'Indicator in Focus screen'**
  String get timeShiftFocusIndicator;

  /// No description provided for @timeShiftFocusIndicatorSub.
  ///
  /// In en, this message translates to:
  /// **'Shows a small icon or two while the displayed time and/or zone deviate from the system time'**
  String get timeShiftFocusIndicatorSub;

  /// No description provided for @timeShiftFrozen.
  ///
  /// In en, this message translates to:
  /// **'Freeze time'**
  String get timeShiftFrozen;

  /// No description provided for @timeShiftFrozenSubOff.
  ///
  /// In en, this message translates to:
  /// **'The time used in the app keeps running from the set moment.'**
  String get timeShiftFrozenSubOff;

  /// No description provided for @timeShiftFrozenSubOn.
  ///
  /// In en, this message translates to:
  /// **'The time used in the app stays at the set moment.'**
  String get timeShiftFrozenSubOn;

  /// No description provided for @timeShiftHint.
  ///
  /// In en, this message translates to:
  /// **'\"{apply}\" sets the moment Epoch uses for all time values – from the past or the future, running or frozen – without changing your device\'s clock. You can return to the system time at any time with \"{reset}\".\nThe setting is not saved by itself: after a restart, Epoch shows the system time – unless you saved a start value (at the bottom of the page). The chosen time zone can also stand in for \"local\".'**
  String timeShiftHint(String apply, String reset);

  /// No description provided for @timeShiftHintApply.
  ///
  /// In en, this message translates to:
  /// **'Applies the selected date and time to the whole app.'**
  String get timeShiftHintApply;

  /// No description provided for @timeShiftHintInput.
  ///
  /// In en, this message translates to:
  /// **'Below the time, a moment can also be entered as a number: Unix time, TAI, GPS time or a Julian date variant.\nIf several scales fit the number, choose one. Once a scale is chosen, the field shows the date and time set above on that scale.\nWhile the field and the date and time disagree, \"{apply}\" stays disabled.'**
  String timeShiftHintInput(String apply);

  /// No description provided for @timeShiftHintRange.
  ///
  /// In en, this message translates to:
  /// **'`{earliest}`\nto\n`{latest}`,\n limited by Unix time and the available IANA time zone data.'**
  String timeShiftHintRange(String earliest, String latest);

  /// No description provided for @timeShiftHintReset.
  ///
  /// In en, this message translates to:
  /// **'Returns the whole app to the system clock and the system time zone.'**
  String get timeShiftHintReset;

  /// No description provided for @timeShiftHintResetToSystemDate.
  ///
  /// In en, this message translates to:
  /// **'Sets the Time Shift selection date to the system date, time of day stays as set.\nBecomes effective only with the \"{apply}\" button.'**
  String timeShiftHintResetToSystemDate(String apply);

  /// No description provided for @timeShiftHintResetToSystemTime.
  ///
  /// In en, this message translates to:
  /// **'Sets the Time Shift selection time to the system time, date stays as set.\nBecomes effective only with the \"{apply}\" button.'**
  String timeShiftHintResetToSystemTime(String apply);

  /// No description provided for @timeShiftHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get timeShiftHours;

  /// No description provided for @timeShiftInput.
  ///
  /// In en, this message translates to:
  /// **'Enter as number'**
  String get timeShiftInput;

  /// No description provided for @timeShiftInputClear.
  ///
  /// In en, this message translates to:
  /// **'Clear input'**
  String get timeShiftInputClear;

  /// No description provided for @timeShiftInputNeedsScale.
  ///
  /// In en, this message translates to:
  /// **'Several scales fit: choose one'**
  String get timeShiftInputNeedsScale;

  /// No description provided for @timeShiftInputNotANumber.
  ///
  /// In en, this message translates to:
  /// **'Not a number'**
  String get timeShiftInputNotANumber;

  /// No description provided for @timeShiftInputOutOfRange.
  ///
  /// In en, this message translates to:
  /// **'Not a moment in the supported range on this scale'**
  String get timeShiftInputOutOfRange;

  /// No description provided for @timeShiftInputRangesHeading.
  ///
  /// In en, this message translates to:
  /// **'Supported values (text input)'**
  String get timeShiftInputRangesHeading;

  /// No description provided for @timeShiftInputScale.
  ///
  /// In en, this message translates to:
  /// **'Scale'**
  String get timeShiftInputScale;

  /// No description provided for @timeShiftMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get timeShiftMinutes;

  /// No description provided for @timeShiftOutOfRange.
  ///
  /// In en, this message translates to:
  /// **'Supported range: {earliest} to {latest}'**
  String timeShiftOutOfRange(String earliest, String latest);

  /// No description provided for @timeShiftRangeHeading.
  ///
  /// In en, this message translates to:
  /// **'Supported range (Time Shift)'**
  String get timeShiftRangeHeading;

  /// No description provided for @timeShiftReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to system clock'**
  String get timeShiftReset;

  /// No description provided for @timeShiftSeconds.
  ///
  /// In en, this message translates to:
  /// **'Seconds'**
  String get timeShiftSeconds;

  /// No description provided for @timeShiftSkippedTime.
  ///
  /// In en, this message translates to:
  /// **'{requested} does not exist because of a clock change, using {used}.'**
  String timeShiftSkippedTime(String requested, String used);

  /// No description provided for @timeShiftStartHint.
  ///
  /// In en, this message translates to:
  /// **'Save the point of time set above to your preferences: the app always starts with this until you change it or remove it.'**
  String get timeShiftStartHint;

  /// No description provided for @timeShiftStartNone.
  ///
  /// In en, this message translates to:
  /// **'Not set – app starts with the system time'**
  String get timeShiftStartNone;

  /// No description provided for @timeShiftStartRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove start value'**
  String get timeShiftStartRemove;

  /// No description provided for @timeShiftStartRemoved.
  ///
  /// In en, this message translates to:
  /// **'Start value removed'**
  String get timeShiftStartRemoved;

  /// No description provided for @timeShiftStartSave.
  ///
  /// In en, this message translates to:
  /// **'Save start value'**
  String get timeShiftStartSave;

  /// No description provided for @timeShiftStartSaved.
  ///
  /// In en, this message translates to:
  /// **'Start value saved'**
  String get timeShiftStartSaved;

  /// No description provided for @timeShiftStartSection.
  ///
  /// In en, this message translates to:
  /// **'App start'**
  String get timeShiftStartSection;

  /// No description provided for @timeShiftStartSummaryFrozen.
  ///
  /// In en, this message translates to:
  /// **'{moment} ({zone}), frozen'**
  String timeShiftStartSummaryFrozen(String moment, String zone);

  /// No description provided for @timeShiftStartSummaryPlaceOnly.
  ///
  /// In en, this message translates to:
  /// **'{zone}, time not shifted'**
  String timeShiftStartSummaryPlaceOnly(String zone);

  /// No description provided for @timeShiftStartSummaryRunning.
  ///
  /// In en, this message translates to:
  /// **'{moment} ({zone}), running'**
  String timeShiftStartSummaryRunning(String moment, String zone);

  /// No description provided for @timeShiftTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timeShiftTime;

  /// No description provided for @timeShiftZone.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get timeShiftZone;

  /// No description provided for @timeShiftZoneAsLocal.
  ///
  /// In en, this message translates to:
  /// **'Use as local time zone'**
  String get timeShiftZoneAsLocal;

  /// No description provided for @timeShiftZoneAsLocalSub.
  ///
  /// In en, this message translates to:
  /// **'Values for \"local\" show this zone instead of your device\'s'**
  String get timeShiftZoneAsLocalSub;

  /// No description provided for @valueTypeAnalogClock12h.
  ///
  /// In en, this message translates to:
  /// **'Analog clock (12h)'**
  String get valueTypeAnalogClock12h;

  /// No description provided for @valueTypeAnalogClock24h.
  ///
  /// In en, this message translates to:
  /// **'Analog clock (24h)'**
  String get valueTypeAnalogClock24h;

  /// No description provided for @valueTypeBinaryClockBcd.
  ///
  /// In en, this message translates to:
  /// **'Binary clock (BCD)'**
  String get valueTypeBinaryClockBcd;

  /// No description provided for @valueTypeBinaryClockColumns.
  ///
  /// In en, this message translates to:
  /// **'Binary clock (columns)'**
  String get valueTypeBinaryClockColumns;

  /// No description provided for @valueTypeBinaryClockString.
  ///
  /// In en, this message translates to:
  /// **'Binary time (string)'**
  String get valueTypeBinaryClockString;

  /// No description provided for @valueTypeCcsdsJulianDate.
  ///
  /// In en, this message translates to:
  /// **'CCSDS Julian Date'**
  String get valueTypeCcsdsJulianDate;

  /// No description provided for @valueTypeCnesJulianDate.
  ///
  /// In en, this message translates to:
  /// **'CNES Julian Date'**
  String get valueTypeCnesJulianDate;

  /// No description provided for @valueTypeDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get valueTypeDate;

  /// No description provided for @valueTypeDateTime.
  ///
  /// In en, this message translates to:
  /// **'Date & Time'**
  String get valueTypeDateTime;

  /// No description provided for @valueTypeDayMinute.
  ///
  /// In en, this message translates to:
  /// **'Day minute'**
  String get valueTypeDayMinute;

  /// No description provided for @valueTypeDayPercent.
  ///
  /// In en, this message translates to:
  /// **'Day percent'**
  String get valueTypeDayPercent;

  /// No description provided for @valueTypeDaySecond.
  ///
  /// In en, this message translates to:
  /// **'Day second'**
  String get valueTypeDaySecond;

  /// No description provided for @valueTypeDecimalTime.
  ///
  /// In en, this message translates to:
  /// **'Decimal time'**
  String get valueTypeDecimalTime;

  /// No description provided for @valueTypeDoomsdayClock.
  ///
  /// In en, this message translates to:
  /// **'Doomsday Clock'**
  String get valueTypeDoomsdayClock;

  /// No description provided for @valueTypeDublinJulianDate.
  ///
  /// In en, this message translates to:
  /// **'Dublin Julian Date'**
  String get valueTypeDublinJulianDate;

  /// No description provided for @valueTypeFuzzyClock.
  ///
  /// In en, this message translates to:
  /// **'Fuzzy clock'**
  String get valueTypeFuzzyClock;

  /// No description provided for @valueTypeFuzzyTime.
  ///
  /// In en, this message translates to:
  /// **'Fuzzy time'**
  String get valueTypeFuzzyTime;

  /// No description provided for @valueTypeGmst.
  ///
  /// In en, this message translates to:
  /// **'GMST'**
  String get valueTypeGmst;

  /// No description provided for @valueTypeGps.
  ///
  /// In en, this message translates to:
  /// **'GPS time (s)'**
  String get valueTypeGps;

  /// No description provided for @valueTypeHexadecimalTime.
  ///
  /// In en, this message translates to:
  /// **'Hexadecimal time'**
  String get valueTypeHexadecimalTime;

  /// No description provided for @valueTypeJulianDate.
  ///
  /// In en, this message translates to:
  /// **'Julian Date'**
  String get valueTypeJulianDate;

  /// No description provided for @valueTypeLmst.
  ///
  /// In en, this message translates to:
  /// **'LMST'**
  String get valueTypeLmst;

  /// No description provided for @valueTypeModifiedJulianDate.
  ///
  /// In en, this message translates to:
  /// **'Modified Julian Date'**
  String get valueTypeModifiedJulianDate;

  /// No description provided for @valueTypeModifiedJulianDate2000.
  ///
  /// In en, this message translates to:
  /// **'Modified Julian Date 2000'**
  String get valueTypeModifiedJulianDate2000;

  /// No description provided for @valueTypeNewEarthTime.
  ///
  /// In en, this message translates to:
  /// **'New Earth Time'**
  String get valueTypeNewEarthTime;

  /// No description provided for @valueTypeOctalTime.
  ///
  /// In en, this message translates to:
  /// **'Octal time'**
  String get valueTypeOctalTime;

  /// No description provided for @valueTypeReducedJulianDate.
  ///
  /// In en, this message translates to:
  /// **'Reduced Julian Date'**
  String get valueTypeReducedJulianDate;

  /// No description provided for @valueTypeRomanNumeralsTime.
  ///
  /// In en, this message translates to:
  /// **'Roman numerals time'**
  String get valueTypeRomanNumeralsTime;

  /// No description provided for @valueTypeSevenSegmentClock.
  ///
  /// In en, this message translates to:
  /// **'Seven-segment clock'**
  String get valueTypeSevenSegmentClock;

  /// No description provided for @valueTypeSwatchBeats.
  ///
  /// In en, this message translates to:
  /// **'Swatch Internet Time'**
  String get valueTypeSwatchBeats;

  /// No description provided for @valueTypeTai.
  ///
  /// In en, this message translates to:
  /// **'Unix time (TAI) (s)'**
  String get valueTypeTai;

  /// No description provided for @valueTypeTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get valueTypeTime;

  /// No description provided for @valueTypeUnixSeconds.
  ///
  /// In en, this message translates to:
  /// **'Unix time (s)'**
  String get valueTypeUnixSeconds;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
