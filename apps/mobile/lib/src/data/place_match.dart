/// Finding the pool place that something new is about, so another source joins it instead of making
/// a second copy. Only ever a suggestion: the user sees it and can change it before saving.
library;

import 'dart:math';

import 'models.dart';

/// How far apart the same name can be and still mean one place, not two branches of a chain.
const _sameNameM = 1000.0;

/// How far apart two spots can be when the names share a telling word ("Vörösmarty Square" and the
/// Christmas market on Vörösmarty tér).
const _sharedWordM = 250.0;

/// How close two spots must be when the names can't be compared (one in Hebrew, one in English).
const _sameSpotM = 40.0;

/// The pool place that one of [names], at [lat] and [lng], is probably about. Null when none is.
Place? findInPool(
  Iterable<String> names,
  Iterable<Place> pool, {
  double? lat,
  double? lng,
  Iterable<String> cities = const [],
}) {
  final mine = names.map(_plain).where((n) => n.isNotEmpty).toSet();
  if (mine.isEmpty) return null;
  final cityWords = cities.expand((c) => _plain(c).split(' ')).toSet();
  final myWords = mine.expand((n) => _telling(n, cityWords)).toSet();

  Place? best;
  var bestRank = 0;
  var bestM = double.infinity;
  for (final p in pool) {
    final m = metersTo(p, lat, lng);
    final theirs = {_plain(p.name), ?_localName(p)};
    var rank = 0;
    if (theirs.any(mine.contains) && (m == null || m <= _sameNameM)) {
      rank = 3;
    } else if (m != null && m <= _sharedWordM && theirs.any((n) => _telling(n, cityWords).any(myWords.contains))) {
      rank = 2;
    } else if (m != null && m <= _sameSpotM && mine.every((n) => _hebrew(n) != _hebrew(p.name))) {
      rank = 1;
    }
    if (rank == 0) continue;
    if (rank > bestRank || (rank == bestRank && (m ?? double.infinity) < bestM)) {
      best = p;
      bestRank = rank;
      bestM = m ?? double.infinity;
    }
  }
  return best;
}

/// The pool place a find from an import is probably about.
Place? findCandidateInPool(Candidate c, TripData data) => findInPool(
  [c.name, ?c.matchedName],
  data.places,
  lat: c.lat,
  lng: c.lng,
  cities: [...data.trip.stops, ?data.trip.destination],
);

/// Meters from [p] to a point, or null when either has no location.
double? metersTo(Place p, double? lat, double? lng) {
  if (!p.hasLocation || lat == null || lng == null) return null;
  final dLat = (p.lat! - lat) * 111320, dLng = (p.lng! - lng) * 111320 * cos(lat * pi / 180);
  return sqrt(dLat * dLat + dLng * dLng);
}

/// The starter list's places have Hebrew names and open their notes with the local one:
/// "Szent István-bazilika · …".
String? _localName(Place p) {
  final notes = p.notes;
  final end = notes?.indexOf(' · ') ?? -1;
  if (end <= 0 || _hebrew(notes!.substring(0, end))) return null;
  return _plain(notes.substring(0, end));
}

bool _hebrew(String s) => RegExp('[א-ת]').hasMatch(s);

const _accents = {
  'á': 'a', 'à': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', 'å': 'a', 'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', //
  'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i', 'ó': 'o', 'ò': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o', 'ő': 'o', 'ø': 'o',
  'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', 'ű': 'u', 'ç': 'c', 'č': 'c', 'ñ': 'n', 'š': 's', 'ž': 'z', 'ß': 'ss',
};

/// Lowercase, without accents or punctuation: "2D Café Beloved" is "2d cafe beloved".
String _plain(String s) => s
    .toLowerCase()
    .split('')
    .map((c) => _accents[c] ?? c)
    .join()
    .replaceAll(RegExp("['’׳״\"`]"), '')
    .replaceAll(RegExp('[^a-z0-9א-ת]+'), ' ')
    .trim();

/// Words that say what kind of place it is, not which one.
const _generic = {
  'street', 'square', 'market', 'christmas', 'park', 'garden', 'gardens', 'museum', 'church', 'bridge', 'castle', //
  'palace', 'tower', 'station', 'hotel', 'house', 'cafe', 'coffee', 'bakery', 'restaurant', 'kitchen', 'pizza',
  'burger', 'food', 'shop', 'store', 'mall', 'center', 'centre', 'city', 'utca', 'kave', 'kavehaz', 'etterem',
  'שוק', 'רחוב', 'כיכר', 'בית', 'קפה', 'מסעדת', 'מסעדה', 'מאפיית', 'מאפייה', 'מוזיאון', 'פארק', 'גשר', 'כנסיית',
  'מרחצאות', 'מלון', 'המולד', 'הגדול',
};

/// The words of a plain name that tell places apart.
Iterable<String> _telling(String plain, Set<String> cityWords) =>
    plain.split(' ').where((w) => w.length >= 4 && !_generic.contains(w) && !cityWords.contains(w));
