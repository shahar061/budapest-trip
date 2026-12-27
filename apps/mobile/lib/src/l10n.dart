import 'package:intl/intl.dart' show DateFormat, NumberFormat, toBeginningOfSentenceCase;
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

export '../l10n/app_localizations.dart';

extension L10nOfContext on BuildContext {
  /// The app's words in the language it is showing.
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// "יום שני", or "Monday".
String weekdayName(AppLocalizations l10n, DateTime d) => DateFormat.EEEE(l10n.localeName).format(d);

/// "ב׳", or "Mon": a single letter is clear in Hebrew only Without the dot German and Portuguese add.
String shortWeekday(AppLocalizations l10n, DateTime d) =>
    DateFormat(l10n.localeName == 'he' ? 'EEEEE' : 'EEE', l10n.localeName).format(d).replaceAll('.', '');

/// The column of [d] in a calendar whose week starts as people reading this language expect:
/// on Sunday in Hebrew, English and Brazilian Portuguese, on Monday in German, Spanish and Italian.
int weekColumn(AppLocalizations l10n, DateTime d) =>
    // FIRSTDAYOFWEEK counts from Monday as 0, DateTime.weekday from Monday as 1.
    (d.weekday - 1 - DateFormat('', l10n.localeName).dateSymbols.FIRSTDAYOFWEEK) % 7;

/// The seven letters over a calendar, in the order of [weekColumn].
List<String> narrowWeekdays(AppLocalizations l10n) {
  final week = [for (var i = 1; i <= 7; i++) DateTime(2023, 1, i)]..sort((a, b) => weekColumn(l10n, a) - weekColumn(l10n, b));
  return [for (final d in week) DateFormat('EEEEE', l10n.localeName).format(d).replaceAll('׳', '')];
}

/// A date or weekday that opens a line: "Domingo", where the language writes "domingo" mid-sentence.
String sentenceCase(AppLocalizations l10n, String text) => toBeginningOfSentenceCase(text, l10n.localeName);

/// A number with one digit after the point, as the language writes it: "1.2", or "1,2".
String oneDecimal(AppLocalizations l10n, double v) => NumberFormat('0.0', l10n.localeName).format(v);
