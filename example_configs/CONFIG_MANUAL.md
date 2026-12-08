# Epoch Configuration Manual

Epoch stores all settings in a single JSON file that can be exported, imported, and edited manually. \
This folder contains ready-to-import **example configurations** and this **reference document**. \
There are also localized configurations in corresponding sub-folders with accompanying screenshots; \
they focus on setting up custom tabs and are otherwise pretty minimal (using defaults as much as possible). \
Try these configs out, tweak them to your liking, and perhaps create your own collection of configs for different purposes.


## Quick Start

1. Open Epoch → Settings → Export preferences
2. Open the exported file in a text editor
3. Make changes following this guide
4. Import via Settings → Import preferences


## File Format

The configuration file is a flat JSON object. All keys are optional — missing keys fall back to Epoch's defaults. \
Default values will show up in config files when a non-default value had been configured previously. \
Values that cannot be used (wrong type, out of range, not parsable) are ignored, and the default applies.
The import lists them. Keys Epoch does not know are not reported.

### Global Settings

| Key                          | Type             | Default                         | Description                                                                                                                                                                                                           |
|------------------------------|------------------|---------------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `active_tab`                 | string           | `0`                             | App will start with the tab used last                                                                                                                                                                                 |
| `all_tabs`                   | array of strings | `[]`                            | Each line contains the settings for one tab (see below)                                                                                                                                                               |
| `date_cw_doy`                | bool             | `true`                          | Show ISO week number and day of year                                                                                                                                                                                  |
| `date_format`                | string           | `"EEE, YYYY-MM-DD"`             | Date display format (see tokens below)                                                                                                                                                                                |
| `day_quarter_color`          | bool             | `true`                          | Show day quarter indicator in night red, cyan, amber, matrix green                                                                                                                                                    |
| `focus_brightness`           | number           | `0.5` (except night[^3])        | Focus screen brightness (0.01–1.0, Android only); values of the wrong type are ignored (the default applies)                                                                                                          |
| `focus_color`                | integer          | `4294967295` (except night[^3]) | Focus screen text color as ARGB integer (see below); values of the wrong type are ignored (the default applies)                                                                                                       |
| `focus_color_mode`           | string           | `"fixed"`                       | Focus screen color: `"fixed"` (the color of `focus_color`), `"dayQuarter"` (follows the quarter of the day: red, cyan, amber, green), `"random"` (a random color at every Focus screen start); not used in night mode |
| `focus_pixel_shift`          | bool             | `true` (Android)                | Burn-in protection for Focus screen through regular pixel shift                                                                                                                                                       |
| `focus_time_shift_indicator` | bool             | `true`                          | Show a Time Shift icon in the Focus screen while the displayed time deviates from the system time                                                                                                                     |
| `hour_format_24`             | bool             | `true`                          | 24-hour clock                                                                                                                                                                                                         |
| `last_export_dir`            | string           | `—`                             | Path to a folder (defaults platform-specific)                                                                                                                                                                         |
| `last_imported_config`[^1]   | string           | `—`                             | Filename of the last imported config                                                                                                                                                                                  |
| `lmst_longitude`             | number           | `—`                             | Longitude in decimal degrees (−180.0 to +180.0)[^6]                                                                                                                                                                   |
| `lmst_mode`                  | string           | `"off"`                         | `"off"`, `"manual"`, `"locationAccess"`                                                                                                                                                                               |
| `locale`                     | string           | `"en"`                          | `"en"` or `"de"`                                                                                                                                                                                                      |
| `night_mode_end`             | string           | `—`                             | End of the night mode time window, "HH:mm" (24-hour)[^4]                                                                                                                                                              |
| `night_mode_start`           | string           | `—`                             | Start of the night mode time window, "HH:mm" (24-hour)[^4]                                                                                                                                                            |
| `optional_part_hidden`       | array of strings | `[]`                            | Value types whose seconds or decimals are hidden by default (not `time` and `dateTime`, they follow `time_format`); unknown names and types without such a part are ignored                                           |
| `startup_focus_value`        | string           | `—`                             | App will start in Focus screen with the configured value type[^2] (unset or `""` = normal start)                                                                                                                      |
| `theme_mode`                 | string           | `"system"`                      | `"light"`, `"dark"`, `"night"`, `"system"`                                                                                                                                                                            |
| `time_format`                | string           | `"HH:mm:ss"`                    | Time display format (see tokens below)                                                                                                                                                                                |
| `time_shift_frozen`          | bool             | `false`                         | Whether time stands still at the start value (see `time_shift_moment`)                                                                                                                                                |
| `time_shift_moment`          | string           | `—`                             | Start value for Time Shift: the moment Epoch starts at, ISO 8601 with Z or a UTC offset, e. g. `"2026-12-24T18:00:00Z"`, between 1970-01-01 and 2038-01-19; unusable values are ignored[^5]                           |
| `time_shift_zone`            | string           | `""`                            | Zone the Time Shift page shows the moment in: `"UTC"`, or an IANA name such as `"Australia/Lord_Howe"`; empty or unknown names = system zone; has no effect on the moment itself                                      |  
| `time_shift_zone_as_local`   | bool             | `false`                         | If true, values with the zone local show `time_shift_zone` instead of the zone of the device (a virtual relocation); ignored if `time_shift_zone` is empty. LMST is not affected: it uses the configured longitude.   | 
| `thousands_sep`              | bool             | `true`                          | Thousands separator in numbers (locale-dependent)                                                                                                                                                                     |
| `zone_display_mode`          | string           | `"full"`                        | `"full"`, `"abbreviation"`, `"offsetLong"`, `"offsetShort"`, `"offsetMini"`, `"hidden"`                                                                                                                               |

[^1]: Information only, setting this by hand has no effect, therefore not included in `epoch_settings_reference.json`.  \
[^2]: If you need a non-default clock change mode or other value-specific settings for the Focus screen, you will have to configure this in a config file and import the file.  \
[^3]: In night mode, the Focus screen always starts in night red at low brightness; changes made there are not saved.  \
[^4]: The night mode time window is only active if start and end are both set and differ; may span midnight; follows the device's system time, not Time Shift.  \
[^5]: An empty string (`""`), together with `time_shift_zone` (must differ from system zone) and `time_shift_zone_as_local` set to `true`, starts the app with the current time for the given zone (virtual relocation only). `time_shift_frozen` is ignored then. This scenario must be set manually in the config file since the app always saves a moment. \
[^6]: In the app, you can use either `.` or `,` as the decimal separator, regardless of the active locale. In the config, only the period is permitted.

> [!TIP]
> * If you want to set up your own configuration from scratch, start with a copy of `epoch_settings_reference.json`, which has all the keys (and non-default values, including a time shift).
> * As an alternative way to reset the whole app to defaults (and bypassing backup!), you can import an empty config (`reset_to_defaults.json`).
> * If you want to "comment out" a setting, rename its key to make it invalid, e.g. append "ooo" for out-of-order. That way you can keep an entry in the config while making the app ignore it.

### Date Format Tokens

| Token  | Example (2026-01-09) | Description             |
|--------|----------------------|-------------------------|
| `YYYY` | 2026                 | Four-digit year         |
| `YY`   | 26                   | Two-digit year          |
| `MM`   | 01                   | Month, zero-padded      |
| `M`    | 1                    | Month, no leading zero  |
| `MMMM` | January              | Month name, full        |
| `MMM`  | Jan                  | Month name, abbreviated |
| `DD`   | 09                   | Day, zero-padded        |
| `D`    | 9                    | Day, no leading zero    |
| `EEEE` | Friday               | Weekday, full           |
| `EEE`  | Fri                  | Weekday, abbreviated    |

Any character not listed above is used as a literal separator. \
Examples: `YYYY-MM-DD`, `DD.MM.YYYY`, `EEE, MMMM D YYYY`

### Time Format Tokens

| Token | Example (08:14:27) | Description           |
|-------|--------------------|-----------------------|
| `HH`  | 08                 | Hour, zero-padded     |
| `H`   | 8                  | Hour, no leading zero |
| `mm`  | 14                 | Minutes, zero-padded  |
| `ss`  | 27                 | Seconds, zero-padded  |

Examples: `HH:mm:ss`, `HH:mm`, `HHmm` \
Note: The 12/24-hour setting applies to all time values uniformly.

### Focus Color Options

| Color           | ARGB integer |
|-----------------|--------------|
| white (default) | 4294967295   |
| night red       | 4293398544   |
| orange          | 4294929664   |
| amber           | 4294947584   |
| matrix green    | 4278255425   |
| cyan            | 4278248959   |
| grey            | 4289769648   |
| magenta         | 4292352864   |
| violet          | 4289956095   |
| azure           | 4282682111   |


## Tab Configuration

### Predefined Tabs

*Civil*, *Technical*, *Astronomical*, and *Curiosities* behave like any custom Watchlist tab –
fully configurable, with edit mode, reset-to-defaults, and full value-type picker. \
The only real difference is that they cannot be renamed.
They can be hidden and re-shown either via their own tab menu (long-press) or via Settings → Tab visibility. \
Their built-in default entries are defined by the app; any user edits are persisted like on any other tab.

### Tabs

Tabs are stored as a JSON array under the key `all_tabs`. \
Each entry is a tab string, its position in the array determines its place in the app.
(It's currently not possible to reorder tabs in the app itself.) \
The string consists of fields separated by tabulator characters (`\t`):

```
"all_tabs": [
  TAB_ID\tCustomNameOrEmpty\tBuiltinKindOrEmpty\tVisible\tENTRY\tENTRY\t...
]
```
- **`TAB_ID`**: a numeric string (millisecond timestamp, or timestamp + counter), must be *unique across all tabs in the file* – duplicate IDs cause entry updates and deletions to target the wrong tab.
- **`CustomNameOrEmpty`**: the tab's name. Leave empty for a built-in tab (Civil/Technical/Astronomical/Curiosities) – its name is always shown localized in the app's current language and cannot be overridden. Required (non-empty) for Watchlist tabs.
- **`BuiltinKindOrEmpty`**: one of `civil`, `technical`, `astronomical`, `curiosities` for a built-in tab, or empty for a Watchlist tab.
- **`Visible`**: `1` (visible) or `0` (hidden). Hidden built-in tabs keep their entries in the file and can be re-shown via Settings → Tab visibility. Hidden Watchlist tabs are not currently reachable from the UI.

**Entries** can be one of:
- time value of a certain value type,
- divider,
- section header.

#### Time Value

```
valueType/zone
valueType/zone|Custom Label
valueType/zone|Custom Label|dst:forceDst
valueType/zone||dst:forceStandard
valueType/zone|nosec
valueType/zone|nodet
valueType/zone|rem
```
> [!NOTE]
> `valueType` and `zone` are obligatory; custom label, forced clock change mode, seconds/decimals and details line settings are optional.  \
> For example: `time/named:Europe/Brussels|dst:forceStandard|nosec`. An empty label slot (`||`) is accepted too.

##### Value types

| `valueType`              | Description                     |
|--------------------------|---------------------------------|
| `date`                   | Current date                    |
| `time`                   | Current time                    |
| `dateTime`               | Date and time combined          |
| `daySecond`              | Seconds elapsed today           |
| `dayMinute`              | Minutes elapsed today           |
| `dayPercent`             | Day progress as percentage      |
| *`sevenSegmentClock`*    | Seven-segment clock             |
| *`analogClock12h`*       | Analog clock (12-hour face)     |
| *`analogClock24h`*       | Analog clock (24-hour face)     |
| `fuzzyTime`              | The time as people say it       |
| *`fuzzyClock`*           | Graphical fuzzy time            |
| `unixSeconds`            | Unix timestamp                  |
| `tai`                    | International Atomic Time       |
| `gps`                    | GPS Time                        |
| `gmst`                   | Greenwich Mean Sidereal Time    |
| `lmst`                   | Local Mean Sidereal Time        |
| `julianDate`             | Julian Date                     |
| `reducedJulianDate`      | Reduced Julian Date             |
| `modifiedJulianDate`     | Modified Julian Date            |
| `dublinJulianDate`       | Dublin Julian Date              |
| `cnesJulianDate`         | CNES Julian Date                |
| `ccsdsJulianDate`        | CCSDS Julian Date               |
| `modifiedJulianDate2000` | MJD relative to J2000.0         |
| `decimalTime`            | Decimal time                    |
| `swatchBeats`            | Swatch Internet Time            |
| `newEarthTime`           | New Earth Time                  |
| *`binaryClockBcd`*       | Binary clock (BCD)              |
| *`binaryClockColumns`*   | Binary clock (columns)          |
| `binaryClockString`      | Binary time (string)            |
| `octalTime`              | Octal time                      |
| `hexadecimalTime`        | Hexadecimal time                |
| `romanNumeralsTime`      | Roman numerals time             |
| `doomsdayClock`          | Doomsday Clock                  |

*Graphical types* in italics.

##### Zones

| `zone`                | Description                |
|-----------------------|----------------------------|
| `local`               | Device local time          |
| `utc`                 | Coordinated Universal Time |
| `named:Europe/Berlin` | Any IANA timezone name     |

> [!IMPORTANT]
> The zone part is mandatory -- even for zone-independent value types (e. g. `gps`). \
> Use `utc` for those. Other values would work technically, but are probably more confusing. \
> Values where the zone is missing will be silently ignored.

##### Clock change mode

The optional suffix is only for zones that have DST:

| Suffix              | Effect                                         |
|---------------------|------------------------------------------------|
| *(none)*            | Automatic (follows current DST rules, default) |
| `dst:forceDst`      | Always show summer time                        |
| `dst:forceStandard` | Always show standard time                      |

##### Seconds and decimals

Some value types have an optional part that can be shown or hidden:
- seconds: `time`, `dateTime`, `dayMinute`, `decimalTime`, `sevenSegmentClock`, `binaryClockBcd`, `binaryClockColumns`, `binaryClockString`, `romanNumeralsTime`
- decimals: `dayPercent`, `swatchBeats`, `newEarthTime`

Whether the part is shown is decided in this order: the suffix of the value itself, then the default for its type, then *shown*.
The default is `optional_part_hidden` for all types except `time` and `dateTime`: for these two,
a `time_format` with seconds (`ss`) shows them, one without hides them.

| Suffix    | Effect                                                                                      |
|-----------|---------------------------------------------------------------------------------------------|
| *(none)*  | the default for the type                                                                    |
| `\|sec`   | shown (forced on); a `time_format` without seconds is extended: `HH:mm` becomes `HH:mm:ss`  |
| `\|nosec` | hidden (forced off); seconds are removed from the `time_format`: `HH:mm:ss` becomes `HH:mm` |

Hidden decimals are cut off, not rounded.

##### Details line

The details line below the value line is the time zone line (`time`, `dateTime`, `daySecond`,
`dayPercent`, `dayMinute`, `decimalTime`), the week and day of the year (`date`), or the angle
(`gmst`, `lmst`). All other value types have none.

| Suffix    | Effect                                                                      |
|-----------|-----------------------------------------------------------------------------|
| *(none)*  | global setting (`zone_display_mode`, `date_cw_doy`, angles shown)           |
| `\|det`   | shown (forced on; with `zone_display_mode` `hidden` the full form is used)  |
| `\|nodet` | hidden (forced off; notices of upcoming clock changes are still shown)      |

##### Remaining time of the day

Some value types can show what is left until the next midnight of their zone instead of what has elapsed:
`time`, `daySecond`, `dayMinute`, `dayPercent`, `decimalTime`, `swatchBeats`, `newEarthTime`, `doomsdayClock`.
On other types the suffix has no effect. A value and its remaining time can be on the same tab.

| Suffix   | Effect                                                                                                               |
|----------|----------------------------------------------------------------------------------------------------------------------|
| *(none)* | what has elapsed, the default                                                                                        |
| `\|rem`  | what is left of the day, e. g. `daySecond` from `86400` (midnight) down to `1`, `time` as a duration from `24:00:00` |  

##### Fuzzy time

`fuzzyTime` shows the time in words with a configurable imprecision. The suffix names the level;
without it the default `fiveMinutes` applies. Values with different levels can be on the same tab.

| Suffix                         | Example at 14:27                 |
|--------------------------------|----------------------------------|
| `\|fz:dayOrNight`              | `day`                            |
| `\|fz:partOfDay`               | `afternoon`                      |
| `\|fz:earlyOrLate`             | `early afternoon`                |
| `\|fz:quarterHour`             | `half past two`                  |
| *(none)* or `\|fz:fiveMinutes` | `twenty-five past two` (default) |
| `\|fz:minute`                  | `twenty-seven minutes past two`  |

Always the 12-hour dial, no seconds, independent of `hour_format_24`; the suffix has no effect on other value types.
`\|fz:fiveMinutes` is accepted, but is not written into the config by the app.
`fuzzyClock` uses the same `\|fz: suffix`, but has no level `minute` (it is treated as `fiveMinutes`).

> [!IMPORTANT]
> The clock change mode (`|dst:forceDst`, `|dst:forceStandard`) and the flags `|sec` and
> `|nosec`, `|det` and `|nodet` as well as `|rem` may be combined and are read in any order after
> the label, e. g. `time/named:Europe/Brussels|nosec|dst:forceStandard|nodet`.
> Epoch itself writes them in a fixed order. As custom labels, these words cannot be used.

#### Divider

```
divider:DIVIDER_ID
```

Renders a horizontal line between entries.

#### Section Header

```
section:SECTION_ID:Section Title
```

Renders a section heading above the following entries.

> [!NOTE]
> A section title starting with `@` is reserved for the app's own built-in, localized section headers (`unix`, `atomic`, `gps`, `sidereal`, `julian`, `internet`, `binaryClock`, `doomsdayClock` – these show translated names that follow the app's current language).
> Your own section titles can start with `@` too; just make sure it does not exactly match one of these reserved keywords.

### Config Example

```json
{
  "active_tab": 4,
  "all_tabs": [
    "1000000000000\t\tcivil\t1",
    "1000000000001\t\ttechnical\t0",
    "1000000000002\t\tastronomical\t0",
    "1000000000003\t\tcuriosities\t0",
    "1000000000004\tMy Tab\t\t1\tdateTime/local|Home\tdivider:2000000000001\tsection:2000000000002:Sidereal\tgmst/utc\tlmst/utc\tdivider:3000000000001\tsection:3000000000002:Julian\tjulianDate/utc\tmodifiedJulianDate/utc\tmodifiedJulianDate2000/utc"
  ],
  "date_format": "EEEE, YYYY-MM-DD",
  "lmst_longitude": 10.2339598,
  "lmst_mode": "manual"
}
```
The four built-in tabs above are shown with an empty entry list purely for brevity in this
example (it's syntactically valid, *Civil* would show with defaults).
In a real config they typically carry their full default entries (cf. `epoch_settings_reference.json`),
or your own customizations of them. \

> [!IMPORTANT]
> In case you have the `all_tabs` array in your config and want to see only your custom tabs in
> the app, you need to specify the built-in tabs explicitly with visibility off (`0`). \
> Otherwise the app will try to restore missing tabs. (This is the case with most of the example
> configs. The built-in tabs are intentionally left out there to prevent the configs from aging.)

> [!TIP]
> The app keeps JSON keys in alphabetical order.
> Though not necessary technically, you might want to do the same when creating configs manually
> to facilitate comparing files.

> [!WARNING]
> Manually edited configuration files can exceed limits enforced by the app UI (e.g. more than the
> max number of values per tab, additional tabs, duplicate entries, trailing dividers, color choice
> for the Focus screen -- try out `0` to make everything invisible...).
>
> Duplicates (the same value twice on a tab) are shown, but the app does not let you leave edit
> mode until they are resolved. \
> Two values are the same if they have the same value type and time zone, clock change mode,
> remaining-time setting and fuzzy time level. Label, seconds and details line do not make a difference.
>
> The app does not validate imported files beyond basic JSON syntax. Use with care.
> Beware of trailing commas as they are not allowed in standard JSON.

## Contributing

Have an interesting configuration to share? Pull requests for new example configs are welcome. \
Please include a brief description of the use case.
