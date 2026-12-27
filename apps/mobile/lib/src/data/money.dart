import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import 'models.dart';

/// Currencies with daily ECB rates (Frankfurter), as packages/core RATE_CURRENCIES.
const rateCurrencies = {
  'AUD', 'BRL', 'CAD', 'CHF', 'CNY', 'CZK', 'DKK', 'EUR', 'GBP', 'HKD', 'HUF', 'IDR', 'ILS', 'INR', 'ISK', //
  'JPY', 'KRW', 'MXN', 'MYR', 'NOK', 'NZD', 'PHP', 'PLN', 'RON', 'SEK', 'SGD', 'THB', 'TRY', 'USD', 'ZAR',
};

/// The short sign of a currency: "Ft", "€", "₪". The code itself when intl has none.
String currencySymbol(String currency) => NumberFormat.simpleCurrency(locale: 'he', name: currency).currencySymbol;

/// An amount with its currency sign, without trailing zeros ("12,500 Ft", "4.50 €"), with the
/// language's own separators ("12.500 Ft", "4,50 €"). English is written as Hebrew is.
String formatMoney(AppLocalizations l10n, double amount, String currency) {
  final whole = amount == amount.roundToDouble();
  final f = NumberFormat.currency(locale: l10n.localeName == 'en' ? 'he' : l10n.localeName, name: currency, symbol: currencySymbol(currency), decimalDigits: whole ? 0 : 2);
  // intl's Hebrew pattern starts with a right-to-left mark; the text around it already is RTL.
  return f.format(amount).replaceAll('\u200F', '');
}

/// Rounded to whole units, for totals.
String formatWhole(AppLocalizations l10n, double amount, String currency) => formatMoney(l10n, amount.roundToDouble(), currency);

double sumHome(Iterable<Expense> list) => list.fold(0, (s, e) => s + e.home);

/// Who owes whom between two people, in home currency. Shared expenses split 50/50; personal ones
/// count only for their payer. Null when the two are even (under half a unit). As `settle` in
/// packages/core.
({String from, String to, double amount})? settle(Iterable<Expense> rows, String a, String b) {
  // Positive: b owes a.
  var net = 0.0;
  for (final r in rows) {
    if (!r.isShared) continue;
    final half = r.home / 2;
    if (r.paidBy == a) {
      net += half;
    } else if (r.paidBy == b) {
      net -= half;
    }
  }
  net = (net * 100).roundToDouble() / 100;
  if (net.abs() < 0.5) return null;
  return net > 0 ? (from: b, to: a, amount: net) : (from: a, to: b, amount: -net);
}

/// Reads an amount as typed on a phone keyboard, whichever way the language writes it: "12,500",
/// "12.500", "4.5", "4,50", "1.234,50". Null when it isn't a positive number.
///
/// Amounts have at most two digits after the point, so a mark before three digits splits
/// thousands, and the last mark before any other number of digits is the point.
double? parseAmount(String s) {
  final typed = s.replaceAll(RegExp(r"[\s'’]"), '').replaceAll('٫', '.');
  final point = RegExp(r'^(.*)[.,](\d{0,2})$').firstMatch(typed);
  final whole = point?.group(1) ?? typed;
  if (!RegExp(r'^\d*$|^[1-9]\d{0,2}([.,]\d{3})+$|^\d+(,\d{3})+$').hasMatch(whole)) return null;
  final v = double.tryParse('${whole.replaceAll(RegExp('[.,]'), '')}.${point?.group(2) ?? ''}0');
  return v == null || v <= 0 || v.isNaN || v.isInfinite ? null : v;
}
