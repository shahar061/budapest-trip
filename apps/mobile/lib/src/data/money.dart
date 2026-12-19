import 'package:intl/intl.dart';

import 'models.dart';

/// Currencies with daily ECB rates (Frankfurter), as packages/core RATE_CURRENCIES.
const rateCurrencies = {
  'AUD', 'BRL', 'CAD', 'CHF', 'CNY', 'CZK', 'DKK', 'EUR', 'GBP', 'HKD', 'HUF', 'IDR', 'ILS', 'INR', 'ISK', //
  'JPY', 'KRW', 'MXN', 'MYR', 'NOK', 'NZD', 'PHP', 'PLN', 'RON', 'SEK', 'SGD', 'THB', 'TRY', 'USD', 'ZAR',
};

/// The short sign of a currency: "Ft", "€", "₪". The code itself when intl has none.
String currencySymbol(String currency) => NumberFormat.simpleCurrency(locale: 'he', name: currency).currencySymbol;

/// An amount with its currency sign, without trailing zeros ("12,500 Ft", "4.5 €").
String formatMoney(double amount, String currency) {
  final whole = amount == amount.roundToDouble();
  final f = NumberFormat.currency(locale: 'he', name: currency, symbol: currencySymbol(currency), decimalDigits: whole ? 0 : 2);
  // intl's Hebrew pattern starts with a right-to-left mark; the text around it already is RTL.
  return f.format(amount).replaceAll('\u200F', '');
}

/// Rounded to whole units, for totals.
String formatWhole(double amount, String currency) => formatMoney(amount.roundToDouble(), currency);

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

/// Reads "12,500" or "4.5" as typed on a phone keyboard. Null when it isn't a positive number.
double? parseAmount(String s) {
  final v = double.tryParse(s.replaceAll(RegExp(r'[,\s]'), '').replaceAll('٫', '.'));
  return v == null || v <= 0 || v.isNaN || v.isInfinite ? null : v;
}
