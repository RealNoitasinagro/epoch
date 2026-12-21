# Changelog

## [Unreleased]

---

## [1.9.0] - 2026-12-21

### Added
- 🆒 Android home screen widgets: text widgets and clock widgets for all value types;
  one value per widget, configured when added; tap to open it in the Focus screen;
  optional own label; widgets show the system time. Seconds and decimals are off by
  default (seven-segment and binary clocks do not show seconds yet)
- Home screen widgets use a small foreground service (low-priority notification)
  and the permissions `FOREGROUND_SERVICE` and `RECEIVE_BOOT_COMPLETED`

### Changed
- binary clocks can take the colors of the Focus screen palette instead of the theme

---

## [1.8.0] - 2026-12-08

### Added
- new value types for Civil: fuzzy time: the time in words, in six levels from "day or
  night" to "minute", and fuzzy clock: a graphical fuzzy time, five levels ([#3](https://github.com/RealNoitasinagro/epoch/issues/3))
- Time Shift allows moments to be specified as numbers from other date-inherent value types (Unix,
  TAI, GPS, JD variants)
- remaining time of the day as an option for time, day second, day minute, day percent, decimal
  time, Swatch beats, New Earth Time and the Doomsday Clock
- redesigned color selection for Focus screen: reduced clutter, less disturbing for night use, more
  choices (new colors orange, magenta, violet, azure; random color, dynamic day quarter color)
- new [example configs](example_configs) for fuzzy time/clock and remaining time

### Changed
- info dialogs: formatting, paragraphs, several links, notes on the display options
  (seconds/decimals, details line, remaining time) and on leap seconds, plus IANA zone
- Time Shift screen layout (help text moved into a dialog and expanded, dynamic tooltips for Apply,
  time zone shown with abbreviation and offset)
- external links now have tooltips showing the URL
- CHANGELOG and README links in About dialog, new Wiki link replacing changelog link in Menu

### Fixed
- copy-to-clipboard buttons: tooltip was not displayed on Android; hold to show tooltip, hold longer
  (1.5 s) to copy without label ([#6](https://github.com/RealNoitasinagro/epoch/issues/6))
- wrongly typed entries in the config could make the app get stuck on a black screen; import
  now warns about values that cannot be used
- the same value could end up twice on a tab (e.g. by resetting a standard-time value to
  automatic), and the second one was hidden in edit mode; now both are shown and edit mode
  cannot be left before the duplicate is resolved
- low contrasts, tooltip and switches color, headline font in night theme; brightness slider color

---

## [1.7.0] - 2026-11-17

### Added
- new value types: day minute and two graphical analog clocks (12 or 24-hour face), all with seconds optional
- Time Shift: allows to specify the time zone (e. g. Lord Howe, saves you the trouble of doing the math in your head
  to convert times between zones); also allows to redefine "local" as the chosen time zone (virtual relocation)
- Time Shift: app can optionally start with a time-shifted moment, running or frozen
- configurable night mode time window in Settings
- seconds and decimals can be hidden for more values (time, date & time, day minute, decimal time, day percent),
  with a global default per value type in Settings and an override for each value on tabs
- details line (time zone, date: week and day of the year, GMST/LMST: hour angle/degrees) can be shown or hidden for each value,
  overriding global settings
- errors during app start are shown on screen, with copyable details, instead of a black screen

### Changed
- all screens now change their seconds exactly with the system clock
- import and reset of preferences also end Time Shift
- Focus screen in night mode always starts in night red at low brightness; changes there are not saved
- Focus screen starts with what's shown on the tab by default, new button to show/hide details line;
  long press only toggles the value itself (i.e. its precision: seconds or decimals)
- Focus screen: long press toggle now only works in the value area (not in controls)
- clock changes in the info dialog show time zone abbreviations and offsets next to the wall-clock times
- time zone search finds old and alternative IANA IDs such as Europe/Amsterdam or Asia/Calcutta,
  and IDs with hyphens such as Etc/GMT-5
- app follows system locale by default (German on German devices, English otherwise)
- value type info texts revised

### Fixed
- values pinned to standard or summer time lost the pinning on restart or import when their seconds were hidden
- day quarter color of values pinned to standard or summer time followed the real local time instead of the displayed one
- scroll position sometimes jumped when toggling between view and edit mode
- empty custom date pattern and overly long custom date/time patterns not caught, missing localization for a few error messages

---

## [1.6.0] - 2026-10-28

### Added
- 🆒 Time Shift (new menu item): show any moment between 1970 and 2038 in all values, running or frozen,
without touching the system clock; title bar shows the real system time meanwhile,
Focus screen has an optional indicator, new config key `focus_time_shift_indicator` (cf. [config manual](https://github.com/RealNoitasinagro/epoch/blob/main/example_configs/CONFIG_MANUAL.md))
- new value type: Roman numerals time under Curiosities (12/24-hour format, seconds optional)
- (more) license texts (CLDR, JetBrains Mono) readable in the app

### Changed
- one shared clock (`EffectiveClock`) for tabs, Focus screen and clock change notices
- time zone handling systematically rebuilt: all 345 IANA zones, found by city, country, capital,
name, abbreviation or offset, in English and German
- offsets, abbreviations and clock changes are derived from the time zone data
- search screen optimized: sorting/ranking, time, count of search results
- TAI and GPS time account for historical leap seconds; Doomsday Clock shows its historical settings
- clock changes in the info dialog show the wall-clock time before and after the change

### Fixed
- day second, day percent, decimal/octal/hexadecimal time had the wrong standard day length on clock change days
- LMST was still shown after deactivation if the app was closed before leaving Settings ([#4](https://github.com/RealNoitasinagro/epoch/issues/4))

---

## [1.5.2] - 2026-10-12

### Added
- build info now has links to Git commit, timezone and IANA websites

### Changed
- dependencies upgraded, most importantly timezone 0.11.1 (IANA db 2025c) -> 0.11.2 (IANA db 2026e)

---

## [1.5.1] - 2026-09-19

### Added
- new Astronomical value types: four more JD variants (Reduced JD, Dublin JD, CNES JD, CCSDS JD)
- exit app button in popup menu

### Changed
- build info now shows Git commit, timezone and IANA database versions (long press on logo or title)

### Fixed
- config with "locationAccess" imported on desktop showed LMST, but no longitude in Settings 
- `update_timezone_to_latest_iana_db.sh` did not keep a clean timezone backup copy
- info text for TAI (continuous timescale, not an epoch starting at 1977-01-01)

---

## [1.5.0] - 2026-09-12

### Added
- new Curiosities time value types: decimal time, octal time ([#2](https://github.com/RealNoitasinagro/epoch/issues/2)),
  hexadecimal time, New Earth Time (NET)
- all tabs now fully configurable (except rename for built-ins), built-in tabs can be hidden
- tab visibility toggles in Settings; hidden built-in tabs can be restored to their original position
- new popup menu for Settings, About and What's New
- option to start the app in Focus mode
- burn-in protection for Focus screen through regular pixel shift (esp. for newer Android devices)
- import function shows last loaded config in Settings
- splash screen with logo and version info, logo in title bar

### Changed
- LMST no longer shown dynamically based on your longitude, needs to be (re)added explicitly
- JSON config format, with backwards compatibility maintained (cf. [config manual](https://github.com/RealNoitasinagro/epoch/blob/main/example_configs/CONFIG_MANUAL.md));
keys renamed for clarity: `lmst_lon` → `lmst_longitude`, `zone_display` → `zone_display_mode`
- more informative date and time format subtitles and improved layout in Settings
- binaryClockString now allows to turn seconds off (on tabs and Focus screen)
- improved copy-to-clipboard: long-press for value only, without label
- improved timezone search by offset to allow decimals: +5.5/5,5 (= +5:30), +8.75/8,75 (= +8:45) etc.

### Fixed
- Settings not always showing correct state immediately after import (previous fix for reset insufficient) 

---

## [1.4.0] - 2026-08-08

### Added
- display the next four clock changes for configured time values with (unpinned) DST in info
- date and time formats configurable (preset and custom options)
- day quarter indicator in different colors (on/off-switch in Settings)
- support for direct config loading on Linux command line
- `example_configs` and [config manual](https://github.com/RealNoitasinagro/epoch/blob/main/example_configs/CONFIG_MANUAL.md) on GitHub

### Changed
- a few common timezone abbreviations localized for German (MEZ, MESZ, OEZ, OESZ, WEZ, WESZ)
- much better timezone search keyword coverage (still WIP)
- graphical binary clocks now allow to turn seconds off, like seven-segment clock
- Swatch beats now show two decimals by default (with option for no decimals)
- max (time value) entries per configurable tab increased from 20 to 30 (sections, dividers don't count)

### Fixed
- Swatch beats were up to half a .beat off (because of unwanted rounding)
- custom labels were reset to default labels on repeated edits
- Curiosities tab scroll issue after immersive mode (final value was not fully visible)

---

## [1.3.0] - 2026-07-20

### Added
- 🆒 1-value always-on focus screen with text color selection (and brightness adjust for Android)
- new value type seven-segment clock
- 7-day advance notice of DST transitions
- global configuration option for the UTC-offset line of a zoned time value

### Changed
- much improved timezone keyword search, esp. coverage (e. g. support for megacities)
- day second and day percent with UTC-offset line for consistency

### Fixed
- numeric timezone abbreviations (e. g. "+0845") were ripped apart
- slider buttons in Settings not always showing correct state immediately after reset
- slight button misalignment (visible on Android only) for dividers and section headers

---

## [1.2.0] - 2026-07-01

### Added
- options to force standard or summer time for zoned time values all year round
- multiple display mode variants of the same timezone on one tab (e.g. Berlin auto + Berlin always-standard)
- visual indicators for summer time/DST status (active/inactive) and pinned display mode 
- automatic longitude detection for LMST (restored without Google Play Services dependency)
- custom section headers and dividers on configurable tabs
- export, import, and reset all preferences (cross-platform, with automatic backup on reset)

### Changed
- better legibility of time values: font replaced with JetBrains Mono, subtitle text size increased  
- graphical value types shown in italics in the value type picker

### Fixed
- missing timezones UTC-12, UTC+8:45, UTC+12:45, UTC+13:45, UTC+14

---

## [1.1.1] - 2026-06-11

### Removed
- geolocator -- longitude config for LMST only manual for now

---

## [1.1.0] - 2026-06-10

### Added
- value count for each tab
- number of available value types in entry picker (per category and in total)
- visual marker for timezone-dependant values
- option to expand the date value type with ISO calendar week and day of the year
- value type: Modified Julian Date 2000 (MJD2000)
- value type: Local Mean Sidereal Time (LMST)
- "What's New" under Settings (references CHANGELOG.md on GitHub main branch, = this file)

### Changed
- up to 4 custom tabs rather than 3
- GMST (and LMST) expressed in time units/hours as well as angular units/degrees

### Fixed
- JulianDate (was off by 0.5 days)
- value tile reordering (tile dragged to the end of the list jumped back to last but one position)
- crashes for outdated timezone names

---

## [1.0.0] - 2026-05-21
