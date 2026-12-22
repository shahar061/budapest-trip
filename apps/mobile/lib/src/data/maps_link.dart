/// Google Maps links, read the same way as `parseMapsLink` in packages/core (stays.ts).
library;

import 'dart:math';

import 'models.dart';

class MapsPoint {
  const MapsPoint(this.lat, this.lng, [this.name]);
  final double lat;
  final double lng;

  /// The place's name, when the link has `/place/<name>`.
  final String? name;
}

bool _valid(double lat, double lng) => lat.abs() <= 90 && lng.abs() <= 180 && !(lat == 0 && lng == 0);

/// The point in a full Google Maps link, or null.
MapsPoint? parseMapsLink(String raw) {
  final u = Uri.tryParse(raw.trim());
  if (u == null || !u.hasScheme || u.host.isEmpty) return null;
  String s;
  try {
    s = Uri.decodeFull(u.toString());
  } catch (_) {
    s = u.toString();
  }
  String? name;
  final nameMatch = RegExp(r'/place/([^/@]+)').firstMatch(u.path);
  if (nameMatch != null) {
    final n = Uri.decodeComponent(nameMatch[1]!).replaceAll('+', ' ').trim();
    name = n.isEmpty ? null : n;
  }
  MapsPoint? point(String a, String b) {
    final lat = double.parse(a), lng = double.parse(b);
    return _valid(lat, lng) ? MapsPoint(lat, lng, name) : null;
  }

  final pin = RegExp(r'!3d(-?\d+(?:\.\d+)?)!4d(-?\d+(?:\.\d+)?)').firstMatch(s);
  if (pin != null) {
    final p = point(pin[1]!, pin[2]!);
    if (p != null) return p;
  }
  for (final key in ['q', 'query', 'll', 'sll', 'destination', 'daddr', 'center']) {
    final v = u.queryParameters[key];
    final m = v == null ? null : RegExp(r'^\s*(-?\d+(?:\.\d+)?)\s*,\s*(-?\d+(?:\.\d+)?)').firstMatch(v);
    if (m != null) {
      final p = point(m[1]!, m[2]!);
      if (p != null) return p;
    }
  }
  final at = RegExp(r'@(-?\d+(?:\.\d+)?),(-?\d+(?:\.\d+)?)').firstMatch(s);
  if (at != null) return point(at[1]!, at[2]!);
  return null;
}

/// Short share links that the web app's server must expand before they show a point.
bool isShortMapsLink(String raw) {
  final h = Uri.tryParse(raw.trim())?.host.toLowerCase() ?? '';
  return h == 'maps.app.goo.gl' || h == 'goo.gl' || h == 'g.co';
}

bool isWebLink(String raw) {
  final u = Uri.tryParse(raw.trim());
  return u != null && (u.scheme == 'http' || u.scheme == 'https') && u.host.contains('.');
}

/// A place's own page in Google Maps, with its photos and ratings (the app if installed, else the
/// browser). Google finds the page by name, address and city; coordinates would only drop a bare pin.
Uri mapsPlaceUri({required String name, String? address, String? city}) {
  final known = [name, ?address].join(', ');
  return Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': [known, if (city != null && !known.toLowerCase().contains(city.toLowerCase())) city].join(', '),
  });
}

/// How far from a trip city's center a place still counts as in it.
const _cityKm = 40;

/// The trip city a point is in, for searching by name. Null when it is far from all of them, or when
/// there is no telling which city it is.
String? tripCityAt(Trip trip, double? lat, double? lng) {
  final cities = trip.cities;
  if (lat == null || lng == null || cities.isEmpty) {
    return trip.stops.length > 1 ? null : trip.stops.firstOrNull ?? trip.destination;
  }
  double km(TripCity c) {
    final dLat = (c.lat - lat) * 111, dLng = (c.lng - lng) * 111 * cos(lat * pi / 180);
    return sqrt(dLat * dLat + dLng * dLng);
  }

  final nearest = cities.reduce((a, b) => km(b) < km(a) ? b : a);
  return km(nearest) <= _cityKm ? nearest.name : null;
}

/// Turn-by-turn directions to a point in Google Maps (the app if installed, else the browser).
/// [travelMode] is Google's own word: walking, transit or driving; it picks when null.
Uri directionsUri(double lat, double lng, {String? travelMode}) =>
    Uri.https('www.google.com', '/maps/dir/', {'api': '1', 'destination': '$lat,$lng', 'travelmode': ?travelMode});
