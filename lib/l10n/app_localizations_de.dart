// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get actionCancel => 'Abbrechen';

  @override
  String get actionDeleteTab => 'Tab löschen';

  @override
  String get actionExitApp => 'Beenden';

  @override
  String get actionHideTab => 'Tab ausblenden';

  @override
  String get actionRenameTab => 'Tab umbenennen';

  @override
  String get actionZoneLocal => 'Lokal (Systemzeitzone)';

  @override
  String get actionZoneNamed => 'Benannte Zeitzone';

  @override
  String get actionZoneUtc => 'UTC';

  @override
  String get appName => 'Epoch';

  @override
  String dataDateSub(int week, int day) {
    return 'Woche $week · Tag $day';
  }

  @override
  String dataTabValueCount(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Werte',
      one: '1 Wert',
      zero: 'keine Werte',
    );
    return '$_temp0';
  }

  @override
  String get dialogAbout => 'Über die App';

  @override
  String get dialogAboutChangelog => 'Änderungshistorie (CHANGELOG)';

  @override
  String get dialogAboutLegalese => '© 2026 RealEarthling';

  @override
  String get dialogAboutReadme => 'Beschreibung der Funktionen (README)';

  @override
  String get dialogAboutText =>
      'Eine Zeitanzeige-App mit vielen Funktionen für Nerds und Hobbyastronomen. Zeigt (nicht nur) die aktuelle Zeit in zivilen, technischen und astronomischen Zeitsystemen an, und ein paar Kuriositäten.';

  @override
  String get fuzzyDayPartAfternoon => 'Nachmittag';

  @override
  String get fuzzyDayPartDeepNight => 'tiefe Nacht';

  @override
  String get fuzzyDayPartEarlyAfternoon => 'früher Nachmittag';

  @override
  String get fuzzyDayPartEarlyEvening => 'früher Abend';

  @override
  String get fuzzyDayPartEarlyMorning => 'früher Morgen';

  @override
  String get fuzzyDayPartEvening => 'Abend';

  @override
  String get fuzzyDayPartLateAfternoon => 'später Nachmittag';

  @override
  String get fuzzyDayPartLateMorning => 'Vormittag';

  @override
  String get fuzzyDayPartMorning => 'Morgen';

  @override
  String get fuzzyDayPartNight => 'Nacht';

  @override
  String get fuzzyDayPartNoon => 'Mittag';

  @override
  String get fuzzyLevelDayOrNight => 'Tag oder Nacht';

  @override
  String get fuzzyLevelEarlyOrLate => 'Früh oder spät';

  @override
  String get fuzzyLevelFiveMinutes => 'Fünf Minuten';

  @override
  String get fuzzyLevelMinute => 'Minute';

  @override
  String get fuzzyLevelPartOfDay => 'Tagesabschnitt';

  @override
  String get fuzzyLevelQuarterHour => 'Viertelstunde';

  @override
  String get fuzzyWordDay => 'Tag';

  @override
  String get fuzzyWordHalf => 'halb';

  @override
  String get fuzzyWordMinutes => 'Minuten';

  @override
  String get fuzzyWordNight => 'Nacht';

  @override
  String get fuzzyWordOClock => 'Uhr';

  @override
  String get fuzzyWordOneMinute => 'eine Minute';

  @override
  String get fuzzyWordPast => 'nach';

  @override
  String get fuzzyWordQuarter => 'viertel';

  @override
  String get fuzzyWordTo => 'vor';

  @override
  String get hintAboutThisValue => 'Über diesen Wert';

  @override
  String get hintAddDivider => 'Trennlinie einfügen';

  @override
  String get hintAddSectionHeader => 'Abschnittsüberschrift einfügen';

  @override
  String get hintAddTab => 'Tab hinzufügen';

  @override
  String get hintAddValue => 'Wert hinzufügen';

  @override
  String get hintBack => 'Zurück';

  @override
  String get hintCopyToClipboard =>
      'Kopieren · Länger gedrückt halten: nur Wert, kein Label';

  @override
  String get hintDeselect => 'Abwählen';

  @override
  String get hintDeselectAll => 'Alle abwählen';

  @override
  String get hintDoneEditing => 'Fertig';

  @override
  String get hintDstStatusIndicatorActive => 'Wert zeigt Sommerzeit';

  @override
  String get hintDstStatusIndicatorInactive =>
      'Wert zeigt Zonenzeit/Standardzeit';

  @override
  String get hintEditLayout => 'Layout bearbeiten';

  @override
  String get hintEditSectionHeader => 'Abschnittsüberschrift bearbeiten';

  @override
  String get hintEditTimeValue => 'Zeitwert bearbeiten';

  @override
  String get hintFocusScreenColor => 'Farbe';

  @override
  String get hintFocusScreenColorDayQuarter => 'Wechselt mit dem Tagesviertel';

  @override
  String get hintFocusScreenColorRandom => 'Bei jedem Start eine andere Farbe';

  @override
  String get hintFocusScreenDetailsOff => 'Detailzeile ausblenden';

  @override
  String get hintFocusScreenDetailsOn => 'Detailzeile einblenden';

  @override
  String get hintFocusScreenExit => 'Doppelt antippen zum Verlassen';

  @override
  String get hintFocusScreenOpen =>
      'Doppelt antippen zum Wechsel in den Fokus-Screen';

  @override
  String get hintFocusScreenToggleDecimalsOff =>
      'Gedrückt halten für Anzeige ohne Dezimalstellen';

  @override
  String get hintFocusScreenToggleDecimalsOn =>
      'Gedrückt halten für Anzeige mit Dezimalstellen';

  @override
  String get hintFocusScreenToggleSecondsOff =>
      'Gedrückt halten für Anzeige ohne Sekunden';

  @override
  String get hintFocusScreenToggleSecondsOn =>
      'Gedrückt halten für Anzeige mit Sekunden';

  @override
  String get hintHelp => 'Hilfe';

  @override
  String hintMatchAlsoCity(String name) {
    return 'Gleiche Zeitzone wie $name';
  }

  @override
  String hintMatchAlsoCountry(String name) {
    return 'Zeitzone gilt auch in $name';
  }

  @override
  String get hintPinnedIndicator => 'Automatische Zeitumstellung deaktiviert';

  @override
  String get hintPixelShiftOff =>
      'Einbrennschutz aus – zum Aktivieren antippen';

  @override
  String get hintPixelShiftOn =>
      'Einbrennschutz an – zum Deaktivieren antippen';

  @override
  String get hintRemoveSelected => 'Markierte entfernen';

  @override
  String get hintResetToDefaults => 'Zurücksetzen';

  @override
  String get hintSelect => 'Auswählen';

  @override
  String get hintSelectAll => 'Alle auswählen';

  @override
  String get hintSelectTimezone => 'Zeitzone auswählen';

  @override
  String get hintSelectValueType => 'Werttyp auswählen';

  @override
  String get hintTimeShiftFuture => 'in die Zukunft';

  @override
  String hintTimeShiftIndicator(String date, String period) {
    return 'Time Shift $period · Systemdatum: $date';
  }

  @override
  String get hintTimeShiftIndicatorTap => 'Antippen zum Ändern oder Aufheben';

  @override
  String get hintTimeShiftPast => 'in die Vergangenheit';

  @override
  String hintTimeShiftPlaceIndicator(String zone, String systemZone) {
    return 'Lokale Zeitzone: $zone (System: $systemZone)';
  }

  @override
  String get hintTimezoneSearch =>
      'Stadt, Land, Zone oder Offset (z. B. UTC+5:30)';

  @override
  String get hintZoneIndicator => 'Zeitzonen-abhängiger Wert';

  @override
  String get infoLeapSeconds =>
      'UTC bekam gelegentlich eine Schaltsekunde hinzugefügt, um der sich verlangsamenden Erdrotation zu folgen, seit 1972 27, zuletzt Ende 2016. Die *Generalkonferenz für Maß und Gewicht* hat im Oktober 2026 beschlossen, ab 2027 keine weiteren mehr einzufügen.';

  @override
  String get infoLinkAnalogClock24h =>
      'https://de.wikipedia.org/wiki/Gro%C3%9Fe_Uhr';

  @override
  String get infoLinkBinaryClockBcd =>
      'https://de.wikipedia.org/wiki/Bin%C3%A4re_Uhr';

  @override
  String get infoLinkBinaryClockColumns =>
      'https://de.wikipedia.org/wiki/Bin%C3%A4re_Uhr';

  @override
  String get infoLinkBinaryClockString =>
      'https://de.wikipedia.org/wiki/Bin%C3%A4re_Uhr';

  @override
  String get infoLinkCcsdsJulianDate =>
      'https://en.wikipedia.org/wiki/Julian_day#Variants';

  @override
  String get infoLinkCnesJulianDate =>
      'https://en.wikipedia.org/wiki/Julian_day#Variants';

  @override
  String get infoLinkDecimalTime =>
      'https://de.wikipedia.org/wiki/Dezimalzeit#Frankreich';

  @override
  String get infoLinkDoomsdayClock => 'https://thebulletin.org/doomsday-clock/';

  @override
  String get infoLinkDublinJulianDate =>
      'https://en.wikipedia.org/wiki/Julian_day#Variants';

  @override
  String get infoLinkGmst => 'https://de.wikipedia.org/wiki/Sternzeit';

  @override
  String get infoLinkGps => 'https://de.wikipedia.org/wiki/GPS-Zeit';

  @override
  String get infoLinkJulianDate =>
      'https://de.wikipedia.org/wiki/Julianisches_Datum';

  @override
  String get infoLinkLeapSeconds =>
      'https://de.wikipedia.org/wiki/Schaltsekunde';

  @override
  String get infoLinkLmst => 'https://de.wikipedia.org/wiki/Sternzeit';

  @override
  String get infoLinkModifiedJulianDate =>
      'https://de.wikipedia.org/wiki/Julianisches_Datum#Modifiziertes_Julianisches_Datum';

  @override
  String get infoLinkModifiedJulianDate2000 =>
      'https://de.wikipedia.org/wiki/Julianisches_Datum#Modifiziertes_Julianisches_Datum';

  @override
  String get infoLinkNewEarthTime =>
      'https://en.wikipedia.org/wiki/New_Earth_Time';

  @override
  String get infoLinkReducedJulianDate =>
      'https://en.wikipedia.org/wiki/Julian_day#Variants';

  @override
  String get infoLinkRomanNumeralsTime =>
      'https://de.wikipedia.org/wiki/R%C3%B6mische_Zahlschrift';

  @override
  String get infoLinkSevenSegmentClock =>
      'https://de.wikipedia.org/wiki/Segmentanzeige#Siebensegmentanzeige';

  @override
  String get infoLinkSwatchBeats =>
      'https://de.wikipedia.org/wiki/Swatch-Internetzeit';

  @override
  String get infoLinkTai =>
      'https://de.wikipedia.org/wiki/Internationale_Atomzeit';

  @override
  String get infoLinkUnixSeconds => 'https://de.wikipedia.org/wiki/Unixzeit';

  @override
  String get infoOptionDecimals =>
      'Die Dezimalstellen lassen sich ausblenden, global pro Werttyp in den Einstellungen, oder für diesen Wert im Edit-Modus. Ausgeblendete Dezimalstellen werden abgeschnitten, nicht gerundet.';

  @override
  String get infoOptionDetailsAngle =>
      'Die Detailzeile unter der Wertzeile zeigt denselben Winkel in Grad. Sie lässt sich für diesen Wert im Edit-Modus ausblenden.';

  @override
  String get infoOptionDetailsDate =>
      'Die Detailzeile unter der Wertzeile zeigt die ISO-Kalenderwoche (Wochen beginnen am Montag, Woche 1 enthält den ersten Donnerstag) und den Tag des Jahres. Sie lässt sich global oder für diesen Wert ausblenden.';

  @override
  String get infoOptionDetailsZone =>
      'Die Detailzeile unter der Wertzeile kann entweder Zeitzonenangaben (Kürzel und/oder UTC-Versatz) anzeigen, oder einen Hinweis innerhalb von 7 Tagen vor einer Zeitumstellung. Die Zeitzonenangaben können global konfiguriert (ein bestimmtes Format, oder „ausgeblendet“ eingestellt) werden. Sie können auch einzeln für diesen Wert ausgeblendet werden. Der Zeitumstellungshinweis erscheint in jedem Fall.';

  @override
  String get infoOptionFuzzyClockLevel =>
      'Die Ungenauigkeitsstufe lässt sich für jeden Wert im Edit-Modus einstellen (Standard: *Fünf Minuten*).\n*Tag oder Nacht*, *Tagesabschnitt* und *Früh oder spät* füllen einen Sektor eines 24-Stunden-Zifferblatts; *Viertelstunde* und *Fünf Minuten* richten den Stundenzeiger auf die Zelle und markieren die Minuten mit einem Bogen.';

  @override
  String get infoOptionFuzzyTimeLevel =>
      'Die Ungenauigkeitsstufe lässt sich für jeden Wert im Edit-Modus einstellen (Standard: *Fünf Minuten*).\nUm 14:27 Uhr:\n*Tag oder Nacht*: `Tag`\n*Tagesabschnitt*: `Nachmittag`\n*Früh oder spät*: `früher Nachmittag`\n*Viertelstunde*: `halb drei`\n*Fünf Minuten*: `fünf vor halb drei`\n*Minute*: `siebenundzwanzig Minuten nach zwei`';

  @override
  String get infoOptionRemaining =>
      'Dieser Werttyp kann anstelle der verstrichenen Zeit anzeigen, was bis zur nächsten Mitternacht seiner Zeitzone noch übrig ist (Edit-Modus: „Rest des Tages anzeigen“).';

  @override
  String get infoOptionSeconds =>
      'Die Sekunden lassen sich ausblenden, global pro Werttyp in den Einstellungen, oder für diesen Wert im Edit-Modus.';

  @override
  String get infoRemainingDayMinute =>
      'Rest: von `1.440:00` um Mitternacht bis hinunter zu `0:01`. An einem Tag mit Zeitumstellung beginnt er bei `1.380:00` oder `1.500:00` (Lord Howe: `1.410:00` oder `1.470:00`; Troll: `1.320:00` oder `1.560:00`).';

  @override
  String get infoRemainingDayPercent =>
      'Rest: von `100,000` um Mitternacht bis knapp über `0`. Der Hinweis oben zur echten Tageslänge gilt hier entsprechend.';

  @override
  String get infoRemainingDaySecond =>
      'Rest: von `86.400` um Mitternacht bis hinunter zu `1`. An einem Tag mit Zeitumstellung beginnt er bei `82.800` oder `90.000` (Lord Howe: `84.600` oder `88.200`; Troll: `79.200` oder `93.600`).';

  @override
  String get infoRemainingDecimalTime =>
      'Rest: von `10ʰ00ᵐ00ˢ` um Mitternacht bis hinunter zu `0ʰ00ᵐ01ˢ`; zusammen mit der verstrichenen Zeit ergeben sich immer genau 10 Dezimalstunden.';

  @override
  String get infoRemainingDoomsdayClock =>
      'Rest: die Zeit bis Mitternacht als Dauer, z. B. `00:01:25`.';

  @override
  String get infoRemainingNewEarthTime =>
      'Rest: von `360°` um Mitternacht UTC bis knapp über `0°`.';

  @override
  String get infoRemainingSwatchBeats =>
      'Rest: von `1.000` um Mitternacht BMT bis knapp über `0`, ohne das `@`, das einen Zeitpunkt kennzeichnet.';

  @override
  String get infoRemainingTime =>
      'Rest: eine Dauer ohne AM/PM, von `24:00:00` um Mitternacht bis hinunter zu `00:00:01`; an einem Tag mit Zeitumstellung `23:00:00` oder `25:00:00` (Lord Howe: `23:30:00` oder `24:30:00`; Troll: `22:00:00` oder `26:00:00`).';

  @override
  String get infoTextAnalogClock12h =>
      'Die aktuelle Uhrzeit in der gewählten Zeitzone als Analoguhr mit 12-Stunden-Ziffernblatt.\nDer Stundenzeiger macht zwei Umrundungen pro Tag. Ab Mittag erscheint „+12“ unterhalb der 12.';

  @override
  String get infoTextAnalogClock24h =>
      'Die aktuelle Uhrzeit in der gewählten Zeitzone als Analoguhr mit 24-Stunden-Ziffernblatt.\nDer Stundenzeiger macht eine Umrundung pro Tag. Minuten und Sekunden sind auf der äußeren Skala abzulesen, die Stunden auf der inneren.';

  @override
  String get infoTextBinaryClockBcd =>
      'Die Stunden, Minuten und Sekunden in der gewählten Zeitzone wie auf einer Wanduhr (24 Stunden zu 60 Minuten zu 60 Sekunden), jede Dezimalziffer binär (BCD, binär codierte Dezimalzahl) in einer eigenen Spalte aus Kreisen dargestellt.\nBeleuchtete Kreise stehen für `1`, unbeleuchtete für `0`. Der unterste Kreis zählt 2^0 = 1, darüber 2^1 = 2, 2^2 = 4 usw.; eine Ziffer ist die Summe ihrer beleuchteten Kreise. Zehnerziffern benötigen 2 oder 3 Bits, Einerziffern 4.';

  @override
  String get infoTextBinaryClockColumns =>
      'Die Stunden, Minuten und Sekunden in der gewählten Zeitzone wie auf einer Wanduhr (24 Stunden zu 60 Minuten zu 60 Sekunden), jeweils als eine Binärzahl in einer eigenen Spalte aus Kreisen (5 Bits für die Stunden, je 6 für Minuten und Sekunden).\nBeleuchtete Kreise stehen für `1`, unbeleuchtete für `0`. Der unterste Kreis zählt 2^0 = 1, darüber 2^1 = 2, 2^2 = 4 usw.; eine Zahl ist die Summe ihrer beleuchteten Kreise.';

  @override
  String get infoTextBinaryClockString =>
      'Die Stunden, Minuten und Sekunden in der gewählten Zeitzone wie auf einer Wanduhr (24 Stunden zu 60 Minuten zu 60 Sekunden), jeweils als Binärzahl mit 5, 6 und 6 Stellen.\nDie letzte Stelle einer Zahl zählt 2^0 = 1, links daneben 2^1 = 2, 2^2 = 4 usw. Beispiel: `10110:110000:010111` ist 22:48:23.';

  @override
  String get infoTextCcsdsJulianDate =>
      'Julianisches Datum CCSDS (CCSDS JD) = JD − 2.436.204,5 (Epoche: `1958-01-01 00:00:00 UT`).\nVom *Consultative Committee for Space Data Systems (CCSDS)* für standardisierte Zeitcodes in der Raumfahrt eingeführt, mit 1958 als historischem Referenzdatum der Internationalen Atomzeit (TAI).';

  @override
  String get infoTextCnesJulianDate =>
      'Julianisches Datum CNES (CNES JD) = JD − 2.433.282,5 (Epoche: `1950-01-01 00:00:00 UT`).\nVom französischen Raumfahrtzentrum *CNES* als kompakte Tageszählung für Raumfahrtberechnungen eingeführt, mit dem Beginn des Jahres 1950 als Referenzepoche.';

  @override
  String get infoTextDate =>
      'Das aktuelle Kalenderdatum in der gewählten Zeitzone.';

  @override
  String get infoTextDateTime =>
      'Das aktuelle Datum und die Uhrzeit in der gewählten Zeitzone, als kombinierter Wert.\nNützlich z. B. für Weltzeituhr-Tabs und zum Kopieren eines vollständigen Zeitstempels.';

  @override
  String get infoTextDayMinute =>
      'Die Minuten seit Mitternacht in der gewählten Zeitzone, von `0` bis `1.439`.\nAn einem Tag mit Zeitumstellung ist die letzte Minute `1.379` oder `1.499` (Lord Howe: `1.409` oder `1.469`; Troll: `1.319` oder `1.559`).';

  @override
  String get infoTextDayPercent =>
      'Der Prozentsatz des verstrichenen Tages in der gewählten Zeitzone, von `0` bis knapp `100`.\nEr bezieht sich auf die echte Tageslänge: an einem Tag mit Zeitumstellung also 23 oder 25 Stunden (Lord Howe: 23,5 oder 24,5; Troll: 22 oder 26) statt 24 Stunden.';

  @override
  String get infoTextDaySecond =>
      'Die Sekunden seit Mitternacht in der gewählten Zeitzone, von `0` bis `86.399`.\nAn einem Tag mit Zeitumstellung ist die letzte Sekunde `82.799` oder `89.999` (Lord Howe: `84.599` oder `88.199`; Troll: `79.199` oder `93.599`).';

  @override
  String get infoTextDecimalTime =>
      'Die Dezimalzeit, die für kurze Zeit in Frankreich in den 1790er Jahren in Gebrauch war, teilt den Tag in 10 Dezimalstunden zu je 100 Minuten mit je 100 Sekunden ein, von `0ʰ00ᵐ00ˢ` bis `9ʰ99ᵐ99ˢ`.\nAn einem normalen Tag dauert eine Dezimalsekunde 0,864 s; an einem Tag mit Zeitumstellung verlängert oder verkürzt sich der Dezimaltag entsprechend der echten Tageslänge.';

  @override
  String get infoTextDoomsdayClock =>
      'Die Weltuntergangsuhr symbolisiert, wie nah die Menschheit der Selbstvernichtung ist; herausgegeben wird sie seit 1947 vom *Bulletin of the Atomic Scientists*.\nEpoch zeigt ihren Wert als Uhrzeit; aktuelle Einstellung: `23:58:35 Uhr`, also `85` Sekunden vor Mitternacht (Januar 2026). Mit Time Shift werden historische Einstellungen angezeigt.';

  @override
  String get infoTextDublinJulianDate =>
      'Dubliner Julianisches Datum (DJD) = JD − 2.415.020 (Epoche: `1899-12-31 12:00:00 UT`).\n1955 von der *Internationalen Astronomischen Union (IAU)* auf ihrer Tagung in Dublin als praktische Tageszählung für astronomische Berechnungen definiert.';

  @override
  String get infoTextFuzzyClock =>
      'Die aktuelle Uhrzeit in der gewählten Zeitzone, als absichtlich ungenaue Uhr, die dieselbe ungefähre Zeit anzeigt wie der Zeitwert *Fuzzy time*.\nBis *Früh oder spät* gibt es keinen Zeiger, nur den gefüllten Teil des Tages. Der Stundenzeiger der feineren Stufen zeigt auf die Mitte der Zelle, nicht auf die genaue Zeit. Es gibt keine Sekunden, und die Minutenstufe überlassen wir den Analoguhren.';

  @override
  String get infoTextFuzzyTime =>
      'Die aktuelle Uhrzeit in der gewählten Zeitzone so, wie man sie sagt, absichtlich ungenau: von nur `Tag` oder `Nacht` bis `siebenundzwanzig Minuten nach zwei`.\nSie nutzt immer das 12-Stunden-Ziffernblatt, unabhängig vom Zeitformat, und zeigt keine Sekunden. Mittag und Mitternacht sind beide `zwölf`, sofern kein Tagesabschnitt angezeigt wird. Die Tagesabschnitte haben feste Grenzen, in allen Sprachen dieselben: Tag ist von 06:00 bis 22:00 Uhr.';

  @override
  String get infoTextGmst =>
      'Greenwich Mean Sidereal Time (GMST), mittlere Greenwicher Sternzeit – der Stundenwinkel des Frühlingspunkts in Greenwich; gibt an, welcher Teil des Himmels sich dort gerade im Zenit befindet.\nEin Sterntag dauert 23 h 56 min 4,09 s, also fast vier Minuten weniger als ein Sonnentag, so dass GMST etwa 3 min 56 s pro Tag an Zeit gegenüber einer Uhr gewinnt und so im Laufe eines Jahres auf einen ganzen Tag mehr kommt.';

  @override
  String get infoTextGps =>
      'Die GPS-Zeit zählt Sekunden seit `1980-01-06 00:00:00 UTC` ohne Schaltsekunden.\nAnfangs stimmte sie mit UTC überein; da UTC seitdem 18 Schaltsekunden eingefügt hat, ist GPS-Zeit 18 s vor UTC und 19 s hinter TAI.';

  @override
  String get infoTextHexadecimalTime =>
      'Die Sekunden seit Mitternacht in der gewählten Zeitzone, dargestellt zur Basis 16 (Hexadezimalsystem), von rechts nach links in Paare gruppiert, von `0_00_00` bis `1_51_7F` an einem normalen Tag.\nEin Tag mit Zeitumstellung endet entsprechend früher oder später.';

  @override
  String get infoTextJulianDate =>
      'Das Julianische Datum (JD) zählt die Tage seit dem Mittag des 1. Januar 4713 v. Chr. im proleptischen Julianischen Kalender (Epoche: `-4712-01-01 12:00:00 UT`).\nDie Standard-Zeitreferenz in der Astronomie zur Berechnung von Zeitintervallen zwischen Ereignissen. Ein JD-Wert ist die Julianische Tageszahl plus der Bruchteil des Tages seit dem vorangegangenen Mittag UT; um Mitternacht UT endet er daher auf ,5.';

  @override
  String get infoTextLmst =>
      'Local Mean Sidereal Time (LMST), lokale mittlere Sternzeit oder mittlere Ortssternzeit – der Stundenwinkel des Frühlingspunkts an Deinem Standort: GMST plus Dein Längengrad (15° = 1 Stunde).';

  @override
  String get infoTextModifiedJulianDate =>
      'Modifiziertes Julianisches Datum (MJD) = JD − 2.400.000,5 (Epoche: `1858-11-17 00:00:00 UT`).\nBeginnt statt um Mittag um Mitternacht und verwendet kleinere Zahlen. 1957 vom *Smithsonian Astrophysical Observatory* für die Verfolgung von Satelliten, darunter die Umlaufbahn von Sputnik, eingeführt.';

  @override
  String get infoTextModifiedJulianDate2000 =>
      'Modifiziertes Julianisches Datum 2000 (MJD2000) = JD − 2.451.544,5 oder MJD − 51.544 (Epoche: `2000-01-01 00:00:00 UTC`).\nWird in der Geodäsie, Geophysik und Raumfahrt verwendet, um Berechnungen durch kleinere Zahlen zu vereinfachen, indem das Referenzdatum an den Beginn des Jahres 2000 verschoben wird.';

  @override
  String get infoTextNewEarthTime =>
      'Die New Earth Time (NET, 1999) teilt den Tag in `360 Grad` ein: `0°` entspricht Mitternacht, `180°` ist Mittag.\nEin Grad dauert 4 Minuten und ist unterteilt in 60 Intervalle von 4 Sekunden. Es gibt keine Zeitzonen, für die ganze Welt gilt dieselbe NET-Zeit. Sie basiert auf UTC+0.';

  @override
  String get infoTextOctalTime =>
      'Die Sekunden seit Mitternacht in der gewählten Zeitzone, dargestellt zur Basis 8 (Oktalsystem) mit sechs Ziffern, von `000000` bis `250577` an einem normalen Tag.\nEin Tag mit Zeitumstellung endet entsprechend früher oder später.';

  @override
  String get infoTextReducedJulianDate =>
      'Reduziertes Julianisches Datum (RJD) = JD − 2.400.000 (Epoche: `1858-11-16 12:00:00 UT`).\nEine einfache Verkürzung des Julianischen Datums, die vor allem in der Astronomie verwendet wird, um kleinere Zahlen zu erhalten, während der ursprüngliche Tageswechsel um Mittag erhalten bleibt.';

  @override
  String get infoTextRomanNumeralsTime =>
      'Die aktuelle Uhrzeit in der gewählten Zeitzone, dargestellt mit römischen Zahlen.\nDa dieses Zahlsystem keine Null kennt, wird hier stellvertretend `N`, der Anfangsbuchstabe von *nulla* (Lateinisch für \'nichts\') verwendet, wie es bereits bei Gelehrten im Mittelalter gebräuchlich war.';

  @override
  String get infoTextSevenSegmentClock =>
      'Die aktuelle Uhrzeit in der gewählten Zeitzone im Radiowecker-Design.';

  @override
  String get infoTextSwatchBeats =>
      'Die Swatch-Internetzeit (1998) teilt den Tag in 1000 .beats von je 86,4 Sekunden, von `@0` bis `@999`.\nEs gibt keine Zeitzonen, für die ganze Welt gilt dieselbe .beat-Zeit. Sie basiert auf UTC+1, von Swatch „Biel Mean Time“ (BMT) genannt.';

  @override
  String get infoTextTai =>
      'Die Internationale Atomzeit (TAI, französisch *Temps Atomique International*) ist eine kontinuierliche Zeitskala ohne Schaltsekunden.\nDa Atomuhren regelmäßig ticken und UTC mehrfach angepasst wurde, ist TAI 37 s vor UTC. Epoch zeigt TAI analog zur Unix-Zeit an (Sekunden seit `1970-01-01 00:00:00 UTC`), d. h. Unix-Zeit plus 37.';

  @override
  String get infoTextTime => 'Die aktuelle Uhrzeit in der gewählten Zeitzone.';

  @override
  String get infoTextUnixSeconds =>
      'Die Sekunden seit der Unix-Epoche: `1970-01-01 00:00:00 UTC`.\nDie Unix-Zeit zählt für jeden Tag genau 86.400 Sekunden und ignoriert Schaltsekunden. Ein Zähler in Form einer vorzeichenbehafteten 32-Bit-Ganzzahl läuft am 19.01.2038 03:14:07 UTC über („Jahr-2038-Problem“); das ist auch die Grenze für Time Shift.';

  @override
  String infoZone(String zone) {
    return 'Zeitzone dieses Werts: `$zone`';
  }

  @override
  String get labelDay => 'TT';

  @override
  String labelDefaultState(String state) {
    return 'Standard: $state';
  }

  @override
  String labelDstChangeInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Tagen',
      one: 'Tag',
    );
    return 'in $days $_temp0';
  }

  @override
  String get labelDstChangeToday => 'heute';

  @override
  String get labelDstChangeTomorrow => 'morgen';

  @override
  String get labelFuzzyTimePrecision => 'Ungenauigkeit';

  @override
  String get labelHours => 'Std';

  @override
  String get labelInfoDisplayOptions => 'Anzeigeoptionen';

  @override
  String get labelLocal => 'Lokal';

  @override
  String get labelLongitude => 'Längengrad (negativ = West)';

  @override
  String get labelMinutes => 'Min';

  @override
  String get labelMonth => 'MM';

  @override
  String get labelNewLabel => 'Bezeichnung';

  @override
  String get labelNewSectionName => 'Abschnittsname';

  @override
  String get labelNewTabName => 'Tab-Name';

  @override
  String get labelNextClockChanges => 'Nächste Zeitumstellungen';

  @override
  String get labelRemaining => 'Rest';

  @override
  String get labelSeconds => 'Sek';

  @override
  String get labelShowDecimals => 'Dezimalstellen anzeigen';

  @override
  String get labelShowDetails => 'Detailzeile anzeigen';

  @override
  String get labelShowRemaining => 'Rest des Tages anzeigen';

  @override
  String get labelShowSeconds => 'Sekunden anzeigen';

  @override
  String get labelYear => 'JJJJ';

  @override
  String get linkWiki => 'Wiki';

  @override
  String messageCopiedValueOnly(String label) {
    return 'Nur Wert kopiert: $label';
  }

  @override
  String messageCopiedWithLabel(String label) {
    return 'Mit Label kopiert: $label\nKnopf länger gedrückt halten, um nur der Wert zu kopieren';
  }

  @override
  String messageDuplicateValue(String label) {
    return '„$label“ wird zweimal angezeigt. Ändere oder entferne einen der beiden Werte, um die Bearbeitung zu beenden. Sommerzeit-Modus, Rest des Tages und Ungenauigkeitsstufe der Fuzzy Time machen Werte verschieden, Bezeichnung, Sekunden und Detailzeile nicht.';
  }

  @override
  String get messageEmptyTab =>
      'Konfigurierbarer Tab.\nBenutze den Edit-Modus, um Werte einzufügen.';

  @override
  String messageMaxValues(int count) {
    return 'Maximal $count Werte erlaubt.';
  }

  @override
  String get messageMissingTabsRestored =>
      'Einige eingebaute Tabs fehlten in der geladenen Konfiguration und wurden wiederhergestellt.';

  @override
  String get messageNoTabsVisible =>
      'Alle Tabs sind ausgeblendet.\nAktiviere einen Tab in Einstellungen, oder lege einen neuen an.';

  @override
  String get messageNoTimezone => 'Keine passende Zeitzone gefunden';

  @override
  String get messagePatternNeedsHour => 'Stunde (H oder HH) erforderlich';

  @override
  String get messagePatternNeedsMinutes => 'Minuten (mm) erforderlich';

  @override
  String get messagePatternNoToken => 'Mindestens ein Datumstoken erforderlich';

  @override
  String messagePatternTooLong(int maxLength) {
    return 'Zu lang: Das Ergebnis könnte $maxLength Zeichen überschreiten';
  }

  @override
  String messagePatternUnknownTokens(String tokens) {
    return 'Unbekannt: $tokens';
  }

  @override
  String get messageSettingsExported => 'Einstellungen exportiert';

  @override
  String get messageSettingsImportFailed =>
      'Import fehlgeschlagen – ungültige Datei';

  @override
  String get messageSettingsImported => 'Einstellungen importiert';

  @override
  String messageSettingsImportedIgnored(int count, String keys) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Einstellungen importiert, $count Werte ignoriert: $keys',
      one: 'Einstellungen importiert, 1 Wert ignoriert: $keys',
    );
    return '$_temp0';
  }

  @override
  String get messageSettingsReset => 'Einstellungen zurückgesetzt';

  @override
  String messageTabReactivated(String resetAction) {
    return 'Tab reaktiviert – entspricht evtl. nicht mehr der Standard-Konfiguration. Bei Bedarf per „$resetAction“ auf dem Tab wiederherstellen.';
  }

  @override
  String get pageSettings => 'Einstellungen';

  @override
  String get pageTimeShift => 'Time Shift';

  @override
  String get sectionAlternative => 'Alternative Zeiteinteilung';

  @override
  String get sectionAtomic => 'Atomuhr';

  @override
  String get sectionDoomsdayClock => 'Weltuntergangsuhr';

  @override
  String get sectionGps => 'Global Positioning System';

  @override
  String get sectionJulian => 'Julianisches Datum';

  @override
  String get sectionLocal => 'Lokale Zeit';

  @override
  String get sectionNumberSystems => 'Zahlensysteme';

  @override
  String get sectionOther => 'Andere Zeitzonen';

  @override
  String get sectionSidereal => 'Sternzeit';

  @override
  String get sectionUnix => 'Unix-Epoche';

  @override
  String get settingsCustomFormat => 'Benutzerdefiniert…';

  @override
  String get settingsDateFormat => 'Datumsformat';

  @override
  String get settingsDateWithDetails => 'Erweitertes Datum';

  @override
  String get settingsDateWithDetailsSub => 'Kalenderwoche, Tag des Jahres';

  @override
  String get settingsDayQuarterColor => 'Tagesviertel-Farbe';

  @override
  String get settingsDayQuarterColorSub1st => '1. rot';

  @override
  String get settingsDayQuarterColorSub2nd => '2. zyan';

  @override
  String get settingsDayQuarterColorSub3rd => '3. gelb';

  @override
  String get settingsDayQuarterColorSub4th => '4. grün';

  @override
  String get settingsDstAlwaysOff => 'Immer Normalzeit';

  @override
  String get settingsDstAlwaysOn => 'Immer Sommerzeit';

  @override
  String get settingsDstAuto => 'Automatisch';

  @override
  String get settingsDstMode => 'Sommerzeit';

  @override
  String get settingsExportImportReset => 'Export, Import und Reset';

  @override
  String get settingsHourFormat => '24-Stunden-Format';

  @override
  String get settingsHourFormatSub => 'Aus = 12-Stunden mit AM/PM';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get settingsLanguageTheme => 'Sprache und Design';

  @override
  String get settingsLmst => 'Lokale Sternzeit';

  @override
  String get settingsLmstLongitudeAuto => 'Ungefähren Standort verwenden';

  @override
  String get settingsLmstLongitudeAutoSub =>
      'Einmalig, ohne GPS, kein Tracking';

  @override
  String get settingsLmstLongitudeDetermineLocation => 'Bestimmen';

  @override
  String get settingsLmstLongitudeManual => 'Längengrad manuell eingeben';

  @override
  String get settingsLmstLongitudeManualSub =>
      'Längengrad in Dezimalgrad (DDD,DDDD) eingeben';

  @override
  String get settingsLmstLongitudeNotYetDetermined => 'Noch nicht bestimmt';

  @override
  String get settingsLmstLongitudeUnavailable =>
      'Standort nicht verfügbar – Standortzugriff aktivieren und Epoch temporär die Berechtigung erteilen, oder Längengrad manuell eingeben';

  @override
  String get settingsLmstOff => 'Nicht anzeigen';

  @override
  String get settingsNightMode => 'Nachtmodus';

  @override
  String get settingsNightModeClear => 'Zeitfenster löschen';

  @override
  String get settingsNightModeHint =>
      'Beginn und Ende festlegen, um zu aktivieren';

  @override
  String get settingsNightModeSub => 'Ersetzt das Design in diesem Zeitfenster';

  @override
  String get settingsOff => 'aus';

  @override
  String get settingsOn => 'an';

  @override
  String get settingsOptionalPart => 'Sekunden und Dezimale';

  @override
  String get settingsOptionalPartAll => 'Alle';

  @override
  String settingsOptionalPartSummary(int hidden, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      hidden,
      locale: localeName,
      other: '$hidden von $total ausgeblendet',
      zero: 'Alle angezeigt',
    );
    return '$_temp0';
  }

  @override
  String get settingsOptionalPartTimeNote =>
      'Uhrzeit und Datum & Uhrzeit folgen dem Zeitformat.';

  @override
  String get settingsPreferencesExport => 'Einstellungen exportieren';

  @override
  String get settingsPreferencesImport => 'Einstellungen importieren';

  @override
  String get settingsPreferencesReset => 'Einstellungen zurücksetzen';

  @override
  String get settingsPreferencesResetBackupTitle =>
      'Backup vor dem Zurücksetzen speichern';

  @override
  String get settingsStartupFocusValue => 'App-Start im Fokus-Modus';

  @override
  String get settingsStartupFocusValueClear => 'Auswahl zurücksetzen';

  @override
  String get settingsStartupFocusValueNone =>
      'Nicht gesetzt – App öffnet mit aktivem Tab';

  @override
  String get settingsTabVisibility => 'Tab-Sichtbarkeit';

  @override
  String get settingsTheme => 'Design';

  @override
  String get settingsThemeDark => 'Dunkel';

  @override
  String get settingsThemeLight => 'Hell';

  @override
  String get settingsThemeNight => 'Nacht (Rot)';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThousandsSep => 'Tausendertrennzeichen';

  @override
  String get settingsThousandsSepSub => 'z. B. 1.746.000 statt 1746000';

  @override
  String get settingsTimeFormat => 'Zeitformat';

  @override
  String get settingsValueDisplay => 'Wertanzeige';

  @override
  String get settingsZoneDisplayMode => 'Zeitzonenangabe';

  @override
  String get settingsZoneDisplayModeAbbreviation => 'Kürzel\n  [MESZ]';

  @override
  String get settingsZoneDisplayModeFull =>
      'Kürzel + Offset\n  [MESZ (UTC+02:00)]';

  @override
  String get settingsZoneDisplayModeHidden => 'Ausgeblendet';

  @override
  String get settingsZoneDisplayModeOffsetLong => 'Offset Lang\n  [UTC+02:00]';

  @override
  String get settingsZoneDisplayModeOffsetMini => 'Offset Mini\n  [+2]';

  @override
  String get settingsZoneDisplayModeOffsetShort => 'Offset Kurz\n  [+02:00]';

  @override
  String get settingsZoneDisplayModeSub => 'Kürzel, UTC-Zeitabstand';

  @override
  String get startupErrorCopied => 'Details kopiert';

  @override
  String get startupErrorCopy => 'Details kopieren';

  @override
  String get startupErrorHint =>
      'Beim Laden der App ist etwas schiefgelaufen. Bitte melde die folgenden Angaben nach Möglichkeit auf GitHub:';

  @override
  String get startupErrorTitle => 'Epoch konnte nicht starten';

  @override
  String get tabAstronomical => 'Astronomisch';

  @override
  String get tabCivil => 'Bürgerlich';

  @override
  String get tabCuriosities => 'Kurioses';

  @override
  String get tabTechnical => 'Technisch';

  @override
  String get timeShiftApply => 'Anwenden';

  @override
  String get timeShiftApplyReasonAlreadyApplied =>
      'Dieser Time Shift ist bereits wirksam';

  @override
  String get timeShiftApplyReasonInvalid => 'Die Zahl ist kein gültiger Wert';

  @override
  String get timeShiftApplyReasonMismatch =>
      'Zahl sowie Datum und Uhrzeit passen nicht zusammen';

  @override
  String get timeShiftApplyReasonNoChange =>
      'Nichts anzuwenden: Datum, Uhrzeit und Zone entsprechen der Systemzeit';

  @override
  String get timeShiftDate => 'Datum';

  @override
  String get timeShiftFocusIndicator => 'Indikator im Fokus-Screen';

  @override
  String get timeShiftFocusIndicatorSub =>
      'Zeigt ein oder zwei kleine Symbole, solange die angezeigte Zeit und/oder Zone von der Systemzeit abweichen';

  @override
  String get timeShiftFrozen => 'Zeit einfrieren';

  @override
  String get timeShiftFrozenSubOff =>
      'Die in der App verwendete Zeit läuft ab dem eingestellten Zeitpunkt weiter.';

  @override
  String get timeShiftFrozenSubOn =>
      'Die in der App verwendete Zeit bleibt beim eingestellten Zeitpunkt stehen.';

  @override
  String timeShiftHint(String apply, String reset) {
    return 'Mit „$apply“ legst Du den Zeitpunkt fest, den Epoch für alle Zeitwerte verwendet – aus Vergangenheit oder Zukunft, fortlaufend oder eingefroren –, ohne die Uhr Deines Geräts zu verändern. Mit „$reset“ kehrst Du zur Systemzeit zurück.\nDie Einstellung wird nicht von selbst gespeichert: Beim nächsten Start zeigt die App Systemzeit – es sei denn, Du hast unten auf der Seite einen Startwert gesetzt. Die gewählte Zeitzone kann auch für „lokal“ stehen.';
  }

  @override
  String get timeShiftHintApply =>
      'Übernimmt das ausgewählte Datum und die Uhrzeit für die gesamte App.';

  @override
  String timeShiftHintInput(String apply) {
    return 'Unter der Uhrzeit lässt sich ein Zeitpunkt auch als Zahl eingeben: Unix-Zeit, TAI, GPS-Zeit oder eine Variante des Julianischen Datums.\nPassen mehrere Skalen zur Zahl, wähle eine aus. Ist eine Skala gewählt, zeigt das Feld Datum und Uhrzeit von oben auf dieser Skala.\nSolange Feld und Datum plus Uhrzeit nicht zusammenpassen, bleibt „$apply“ gesperrt.';
  }

  @override
  String timeShiftHintRange(String earliest, String latest) {
    return '`$earliest`\nbis\n`$latest`,\nbegrenzt durch den Unix-Zeitstempel und die verfügbaren IANA-Zeitzonendaten.';
  }

  @override
  String get timeShiftHintReset =>
      'Setzt die gesamte App auf Systemuhr und Systemzeitzone zurück.';

  @override
  String timeShiftHintResetToSystemDate(String apply) {
    return 'Setzt das Time-Shift-Auswahl-Datum auf das Systemdatum, die Uhrzeit bleibt wie eingestellt.\nWird erst mit dem „$apply“-Knopf wirksam.';
  }

  @override
  String timeShiftHintResetToSystemTime(String apply) {
    return 'Setzt die Time-Shift-Auswahl-Uhrzeit auf die Systemzeit, das Datum bleibt wie eingestellt.\nWird erst mit dem „$apply“-Knopf wirksam.';
  }

  @override
  String get timeShiftHours => 'Stunden';

  @override
  String get timeShiftInput => 'Als Zahl eingeben';

  @override
  String get timeShiftInputClear => 'Eingabe löschen';

  @override
  String get timeShiftInputNeedsScale => 'Mehrere Skalen passen: bitte wählen';

  @override
  String get timeShiftInputNotANumber => 'Keine Zahl';

  @override
  String get timeShiftInputOutOfRange =>
      'Auf dieser Skala kein Zeitpunkt im unterstützten Bereich';

  @override
  String get timeShiftInputRangesHeading => 'Unterstützte Werte (Texteingabe)';

  @override
  String get timeShiftInputScale => 'Skala';

  @override
  String get timeShiftMinutes => 'Minuten';

  @override
  String timeShiftOutOfRange(String earliest, String latest) {
    return 'Unterstützter Bereich: $earliest bis $latest';
  }

  @override
  String get timeShiftRangeHeading => 'Unterstützter Bereich (Time Shift)';

  @override
  String get timeShiftReset => 'Zurücksetzen auf Systemuhr';

  @override
  String get timeShiftSeconds => 'Sekunden';

  @override
  String timeShiftSkippedTime(String requested, String used) {
    return '$requested gibt es wegen einer Zeitumstellung nicht, verwendet wird $used.';
  }

  @override
  String get timeShiftStartHint =>
      'Den oben eingestellten Zeitpunkt in Deinen Einstellungen speichern: Die App startet immer damit, bis Du ihn änderst oder entfernst.';

  @override
  String get timeShiftStartNone =>
      'Nicht gesetzt – App startet mit der Systemzeit';

  @override
  String get timeShiftStartRemove => 'Startwert entfernen';

  @override
  String get timeShiftStartRemoved => 'Startwert entfernt';

  @override
  String get timeShiftStartSave => 'Startwert speichern';

  @override
  String get timeShiftStartSaved => 'Startwert gespeichert';

  @override
  String get timeShiftStartSection => 'App-Start';

  @override
  String timeShiftStartSummaryFrozen(String moment, String zone) {
    return '$moment ($zone), eingefroren';
  }

  @override
  String timeShiftStartSummaryPlaceOnly(String zone) {
    return '$zone, Zeit nicht verschoben';
  }

  @override
  String timeShiftStartSummaryRunning(String moment, String zone) {
    return '$moment ($zone), fortlaufend';
  }

  @override
  String get timeShiftTime => 'Uhrzeit';

  @override
  String get timeShiftZone => 'Zeitzone';

  @override
  String get timeShiftZoneAsLocal => 'Als lokale Zeitzone verwenden';

  @override
  String get timeShiftZoneAsLocalSub =>
      'Werte mit „lokal“ zeigen diese Zone statt der Zone des Geräts';

  @override
  String get valueTypeAnalogClock12h => 'Analoguhr (12h)';

  @override
  String get valueTypeAnalogClock24h => 'Analoguhr (24h)';

  @override
  String get valueTypeBinaryClockBcd => 'Binäruhr (BCD)';

  @override
  String get valueTypeBinaryClockColumns => 'Binäruhr (Spalten)';

  @override
  String get valueTypeBinaryClockString => 'Binärzeit (String)';

  @override
  String get valueTypeCcsdsJulianDate => 'Julianisches Datum CCSDS';

  @override
  String get valueTypeCnesJulianDate => 'Julianisches Datum CNES';

  @override
  String get valueTypeDate => 'Datum';

  @override
  String get valueTypeDateTime => 'Datum & Uhrzeit';

  @override
  String get valueTypeDayMinute => 'Tagesminute';

  @override
  String get valueTypeDayPercent => 'Tagesprozent';

  @override
  String get valueTypeDaySecond => 'Tagessekunde';

  @override
  String get valueTypeDecimalTime => 'Dezimalzeit';

  @override
  String get valueTypeDoomsdayClock => 'Doomsday Clock';

  @override
  String get valueTypeDublinJulianDate => 'Dubliner Julianisches Datum';

  @override
  String get valueTypeFuzzyClock => 'Fuzzy clock';

  @override
  String get valueTypeFuzzyTime => 'Fuzzy time';

  @override
  String get valueTypeGmst => 'GMST';

  @override
  String get valueTypeGps => 'GPS-Zeit (s)';

  @override
  String get valueTypeHexadecimalTime => 'Hexadezimalzeit';

  @override
  String get valueTypeJulianDate => 'Julianisches Datum';

  @override
  String get valueTypeLmst => 'LMST';

  @override
  String get valueTypeModifiedJulianDate => 'Modifiziertes Julianisches Datum';

  @override
  String get valueTypeModifiedJulianDate2000 =>
      'Modifiziertes Julianisches Datum 2000';

  @override
  String get valueTypeNewEarthTime => 'New Earth Time';

  @override
  String get valueTypeOctalTime => 'Oktalzeit';

  @override
  String get valueTypeReducedJulianDate => 'Reduziertes Julianisches Datum';

  @override
  String get valueTypeRomanNumeralsTime => 'Römische-Zahlen-Zeit';

  @override
  String get valueTypeSevenSegmentClock => 'Sieben-Segment-Uhr';

  @override
  String get valueTypeSwatchBeats => 'Swatch-Internetzeit';

  @override
  String get valueTypeTai => 'Unix-Zeit (TAI) (s)';

  @override
  String get valueTypeTime => 'Uhrzeit';

  @override
  String get valueTypeUnixSeconds => 'Unix-Zeit (s)';
}
