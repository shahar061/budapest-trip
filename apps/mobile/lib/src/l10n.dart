import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

export '../l10n/app_localizations.dart';

extension L10nOfContext on BuildContext {
  /// The app's words in the language it is showing.
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// "יום שני", or "Monday".
String weekdayName(AppLocalizations l10n, DateTime d) => DateFormat.EEEE(l10n.localeName).format(d);

/// "ב׳", or "Mon": a single letter is clear in Hebrew only.
String shortWeekday(AppLocalizations l10n, DateTime d) =>
    DateFormat(l10n.localeName == 'he' ? 'EEEEE' : 'EEE', l10n.localeName).format(d);

/// The seven letters over a calendar, Sunday first.
List<String> narrowWeekdays(AppLocalizations l10n) => [
  // 2023 started on a Sunday.
  for (var i = 1; i <= 7; i++) DateFormat('EEEEE', l10n.localeName).format(DateTime(2023, 1, i)).replaceAll('׳', ''),
];
