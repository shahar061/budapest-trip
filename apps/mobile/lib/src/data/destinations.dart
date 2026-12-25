import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import '../../l10n/app_localizations.dart';

/// A city picked for a new trip, with what the trip row needs: where it is, and the timezone and
/// money that the trip's settings start from.
class Destination {
  const Destination({
    required this.name,
    required this.countryCode,
    required this.lat,
    required this.lng,
    required this.bbox,
    required this.timezone,
    this.region = '',
    this.localCurrency = '',
  });

  /// "בודפשט"
  final String name;

  /// "HU"
  final String countryCode;
  final double lat;
  final double lng;

  /// West, south, east, north.
  final List<double> bbox;
  final String timezone;

  /// "הונגריה", shown under the name in suggestions.
  final String region;

  /// Empty when the ECB has no rates for the country's money: the user then picks one.
  final String localCurrency;

  /// The shape `trips.stops` stores, the same as the web form sends.
  Map<String, dynamic> toStop() => {'destination': name, 'countryCode': countryCode, 'lat': lat, 'lng': lng, 'bbox': bbox};

  bool samePlace(Destination o) => o.lat == lat && o.lng == lng;
}

/// The most cities one trip can have, as in `@trip/core`.
const maxTripStops = 8;

/// Cities and regions matching a query, from Open-Meteo's geocoder: free, no key, understands
/// Hebrew, and gives each result its timezone. The web form searches the same way.
class DestinationSearch {
  DestinationSearch({http.Client? client}) : _http = client ?? http.Client();

  final http.Client _http;

  /// Names come back in [language].
  Future<List<Destination>> search(String query, {required String language}) async {
    final q = query.trim();
    if (q.length < 2 || q.length > 80) return const [];
    final res = await _http
        .get(Uri.https('geocoding-api.open-meteo.com', '/v1/search', {'name': q, 'count': '6', 'language': language, 'format': 'json'}))
        .timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) throw Exception('Destination search failed (${res.statusCode})');
    return parseDestinations(jsonDecode(res.body));
  }
}

/// Open-Meteo's answer as destinations. Results without a country or timezone are left out.
List<Destination> parseDestinations(Object? body) {
  final results = body is Map ? body['results'] : null;
  if (results is! List) return const [];
  return [
    for (final r in results.whereType<Map>())
      if (r['country_code'] is String && r['timezone'] is String && r['name'] is String)
        _destination(r),
  ];
}

Destination _destination(Map r) {
  final name = r['name'] as String;
  final code = (r['country_code'] as String).toUpperCase();
  final lat = (r['latitude'] as num).toDouble();
  final lng = (r['longitude'] as num).toDouble();
  final admin = r['admin1'] as String?;
  final region = [if (admin != null && admin != name) admin, if (r['country'] is String) r['country'] as String].join(', ');
  return Destination(
    name: name,
    countryCode: code,
    lat: lat,
    lng: lng,
    bbox: cityBox(lat, lng),
    timezone: r['timezone'] as String,
    region: region,
    localCurrency: countryCurrency[code] ?? '',
  );
}

/// A box of about 35 × 35 km around a city center, as the web app makes: place search keeps only
/// results inside it.
List<double> cityBox(double lat, double lng) {
  const dLat = 0.16;
  final dLng = math.min(0.16 / math.cos(lat * math.pi / 180), 1.0);
  double r(double n) => (n * 1000).round() / 1000;
  return [r(lng - dLng), r(lat - dLat), r(lng + dLng), r(lat + dLat)];
}

/// The box around every stop's box, or null when there are none.
List<double>? unionBox(List<Destination> stops) {
  if (stops.isEmpty) return null;
  return [
    stops.map((s) => s.bbox[0]).reduce(math.min),
    stops.map((s) => s.bbox[1]).reduce(math.min),
    stops.map((s) => s.bbox[2]).reduce(math.max),
    stops.map((s) => s.bbox[3]).reduce(math.max),
  ];
}

/// "לונדון", "לונדון ומנצ׳סטר", "לונדון, מנצ׳סטר וליברפול".
String joinNames(AppLocalizations l10n, List<String> names) {
  if (names.length <= 1) return names.isEmpty ? '' : names.first;
  return l10n.listAnd(names.sublist(0, names.length - 1).join(', '), names.last);
}

/// A country code ("HU") as its flag emoji, or '' for anything else.
String flagEmoji(String countryCode) {
  if (!RegExp(r'^[A-Za-z]{2}$').hasMatch(countryCode)) return '';
  return String.fromCharCodes(countryCode.toUpperCase().codeUnits.map((c) => 0x1F1E6 + c - 65));
}

final _emailRe = RegExp(r'^[^\s@,;]+@[^\s@,;]+\.[^\s@,;]{2,}$');

/// Loose check for "looks like an email": the invite only matters once that person signs in with it.
bool isEmail(String s) => _emailRe.hasMatch(s);

/// The most companions one trip form invites at once, as on the web.
const maxPartners = 20;

const _euro = ['AD', 'AT', 'BE', 'BG', 'CY', 'DE', 'EE', 'ES', 'FI', 'FR', 'GR', 'HR', 'IE', 'IT', 'LT', 'LU', 'LV', 'MC', 'ME', 'MT', 'NL', 'PT', 'SI', 'SK', 'SM', 'VA', 'XK'];

/// Local money by country, for the currencies the ECB publishes rates for (the same list as the web).
final countryCurrency = <String, String>{
  for (final c in _euro) c: 'EUR',
  'AU': 'AUD', 'BR': 'BRL', 'CA': 'CAD', 'CH': 'CHF', 'LI': 'CHF', 'CN': 'CNY', 'CZ': 'CZK', 'DK': 'DKK', 'GB': 'GBP', //
  'HK': 'HKD', 'HU': 'HUF', 'ID': 'IDR', 'IL': 'ILS', 'IN': 'INR', 'IS': 'ISK', 'JP': 'JPY', 'KR': 'KRW', 'MX': 'MXN', //
  'MY': 'MYR', 'NO': 'NOK', 'NZ': 'NZD', 'PH': 'PHP', 'PL': 'PLN', 'RO': 'RON', 'SE': 'SEK', 'SG': 'SGD', 'TH': 'THB', //
  'TR': 'TRY', 'US': 'USD', 'ZA': 'ZAR',
};
