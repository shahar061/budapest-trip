import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models.dart';
import 'money.dart';

/// Exchange rates from Frankfurter (ECB, free, no key), the same source the web app uses.
class Rates {
  Rates({http.Client? client, DateTime Function()? now})
      : _http = client ?? http.Client(),
        _now = now ?? DateTime.now;

  final http.Client _http;
  final DateTime Function() _now;

  /// Rates already fetched: `${home}|${day}` -> currency -> home units per unit.
  final _book = <String, Map<String, double>>{};

  /// Units of [home] per one unit of [currency] on [day] (today's for a future day). Null when the
  /// ECB has no rate for it or the network fails.
  Future<double?> rateToHome(String currency, String home, DateTime day) async {
    if (currency == home) return 1;
    if (!rateCurrencies.contains(currency) || !rateCurrencies.contains(home)) return null;
    final today = _now();
    final asked = day.isAfter(today) ? today : day;
    final key = '$home|${isoDay(asked)}';
    final known = _book[key]?[currency];
    if (known != null) return known;
    try {
      final res = await _http
          .get(Uri.https('api.frankfurter.dev', '/v1/${isoDay(asked)}', {'base': home, 'symbols': currency}))
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return null;
      final perHome = ((jsonDecode(res.body) as Map<String, dynamic>)['rates'] as Map<String, dynamic>?)?[currency] as num?;
      if (perHome == null || perHome == 0) return null;
      final rate = 1 / perHome;
      (_book[key] ??= {})[currency] = rate;
      return rate;
    } catch (_) {
      return null;
    }
  }
}
