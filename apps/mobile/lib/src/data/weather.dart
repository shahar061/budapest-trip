import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'checklist.dart' show daysBetween;
import 'models.dart';
import 'offline_cache.dart';
import 'providers.dart';
import 'stays.dart';

/// What the sky does, from the WMO codes Open-Meteo uses.
enum Sky {
  clear,
  partly,
  cloudy,
  fog,
  rain,
  snow,
  storm;

  static Sky ofCode(int code) => switch (code) {
    0 => clear,
    1 || 2 => partly,
    3 => cloudy,
    45 || 48 => fog,
    71 || 73 || 75 || 77 || 85 || 86 => snow,
    95 || 96 || 99 => storm,
    >= 51 && <= 82 => rain,
    _ => cloudy,
  };

  bool get wet => this == rain || this == snow || this == storm;
}

/// From this chance of rain or snow on, the app speaks up.
const wetChance = 50;

/// Today is the first of the 16 days a forecast covers.
const forecastReach = 15;

/// Beyond this many days ahead a forecast is only an estimate.
const forecastSolid = 7;

DateTime _dateOf(DateTime t) => DateTime(t.year, t.month, t.day);
DateTime _addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// One hour of a day, from [hour]:00 to the next.
class HourWeather {
  const HourWeather({required this.hour, required this.temp, required this.sky, required this.chance, this.night = false});

  final int hour;
  final int temp;
  final Sky sky;

  /// Chance of rain or snow, 0 to 100.
  final int chance;
  final bool night;

  bool get wet => chance >= wetChance;

  /// Rain or snow for an hour that is likely wet, even if its own code says only clouds.
  Sky get wetSky => sky.wet ? sky : (temp <= 0 ? Sky.snow : Sky.rain);
}

class DayWeather {
  const DayWeather({required this.day, required this.max, required this.min, required this.sky, required this.code, this.hours = const [], this.sunset, this.wind});

  final DateTime day;
  final int max;
  final int min;
  final Sky sky;
  final int code;
  final List<HourWeather> hours;

  /// "16:38".
  final String? sunset;

  /// The strongest wind, km/h.
  final int? wind;

  HourWeather? at(int hour) => hours.where((h) => h.hour == hour).firstOrNull;

  /// The first stretch of likely rain or snow from [from] o'clock on. [end] is 24 when it runs into
  /// the night.
  WetSpell? spell([int from = 0]) {
    final ahead = [for (final h in hours) if (h.hour >= from) h];
    final start = ahead.indexWhere((h) => h.wet);
    if (start < 0) return null;
    final run = ahead.skip(start).takeWhile((h) => h.wet).toList();
    return WetSpell(sky: _worst(run), start: run.first.hour, end: run.last.hour + 1, chance: _most(run));
  }
}

class WetSpell {
  const WetSpell({required this.sky, required this.start, required this.end, required this.chance});

  final Sky sky;
  final int start;
  final int end;
  final int chance;
}

int _most(Iterable<HourWeather> hours) => hours.fold(0, (m, h) => h.chance > m ? h.chance : m);
Sky _worst(Iterable<HourWeather> hours) => hours.fold(Sky.rain, (m, h) => h.wetSky.index > m.index ? h.wetSky : m);

/// The weather while we are at a stop.
class StopWeather {
  const StopWeather({required this.temp, required this.sky, required this.night, this.wet, this.chance = 0});

  final int temp;
  final Sky sky;
  final bool night;

  /// Rain, snow or a storm that is likely during the stop.
  final Sky? wet;
  final int chance;
}

/// A city's forecast, as Open-Meteo answered it at [fetchedAt].
class CityForecast {
  const CityForecast({required this.fetchedAt, required this.days});

  factory CityForecast.fromJson(Map<String, dynamic> json, DateTime fetchedAt) {
    final daily = json['daily'] as Map;
    final hourly = json['hourly'] as Map? ?? const {};
    num? value(Map from, String key, int i) {
      final list = from[key] as List?;
      return list == null || i >= list.length ? null : list[i] as num?;
    }

    final byDay = <String, List<HourWeather>>{};
    final times = (hourly['time'] as List?)?.cast<String>() ?? const [];
    for (final (i, time) in times.indexed) {
      final temp = value(hourly, 'temperature_2m', i);
      if (temp == null) continue;
      // Rain is reported for the hour before each time, so what falls from 18:00 to 19:00 is at
      // 19:00. Clouds are reported for the moment itself.
      final after = i + 1 < times.length ? i + 1 : i;
      final here = Sky.ofCode((value(hourly, 'weather_code', i) ?? 3).toInt());
      final falls = Sky.ofCode((value(hourly, 'weather_code', after) ?? 3).toInt());
      byDay.putIfAbsent(time.substring(0, 10), () => []).add(
        HourWeather(
          hour: int.parse(time.substring(11, 13)),
          temp: temp.round(),
          sky: falls.wet || here.wet ? falls : here,
          chance: (value(hourly, 'precipitation_probability', after) ?? 0).round(),
          night: value(hourly, 'is_day', i) == 0,
        ),
      );
    }

    return CityForecast(
      fetchedAt: fetchedAt,
      days: [
        for (final (i, date) in (daily['time'] as List).cast<String>().indexed)
          // The last day can come back empty.
          if (value(daily, 'temperature_2m_max', i) case final max?)
            if (value(daily, 'temperature_2m_min', i) case final min?)
              if (value(daily, 'weather_code', i) case final code?)
                DayWeather(
                  day: DateTime.parse(date),
                  max: max.round(),
                  min: min.round(),
                  code: code.toInt(),
                  sky: Sky.ofCode(code.toInt()),
                  hours: byDay[date] ?? const [],
                  sunset: ((daily['sunset'] as List?)?.elementAtOrNull(i) as String?)?.substring(11, 16),
                  wind: value(daily, 'wind_speed_10m_max', i)?.round(),
                ),
      ],
    );
  }

  final DateTime fetchedAt;
  final List<DayWeather> days;

  DayWeather? on(DateTime day) => days.where((d) => sameDay(d.day, day)).firstOrNull;
}

/// Forecasts from Open-Meteo (free for non-commercial use, no key). Each is saved on the phone and
/// asked for again once it is an hour old; without signal the saved one is used, whatever its age.
class Forecasts {
  Forecasts(this._cache, {http.Client? client, DateTime Function()? now}) : _http = client ?? http.Client(), _now = now ?? DateTime.now;

  final OfflineCache _cache;
  final http.Client _http;
  final DateTime Function() _now;

  static const fresh = Duration(hours: 1);

  /// Null when there is neither an answer nor a saved forecast. It never marks the app offline:
  /// the trip itself may well be reachable.
  Future<CityForecast?> read(double lat, double lng, {required String? user}) async {
    // About a kilometre: close enough for weather, and one saved forecast per city.
    final (y, x) = (lat.toStringAsFixed(2), lng.toStringAsFixed(2));
    final key = 'weather-$y-$x';
    final saved = user == null ? null : _parse(await _cache.read(user, key));
    if (saved != null) {
      final age = _now().difference(saved.fetchedAt);
      if (!age.isNegative && age < fresh) return saved;
    }
    try {
      final res = await _http
          .get(
            Uri.https('api.open-meteo.com', '/v1/forecast', {
              'latitude': y,
              'longitude': x,
              'daily': 'weather_code,temperature_2m_max,temperature_2m_min,sunset,wind_speed_10m_max',
              'hourly': 'temperature_2m,precipitation_probability,weather_code,is_day',
              'timezone': 'auto',
              'forecast_days': '${forecastReach + 1}',
            }),
          )
          .timeout(readTimeout);
      if (res.statusCode != 200) return saved;
      final json = {'at': _now().toIso8601String(), 'forecast': jsonDecode(utf8.decode(res.bodyBytes))};
      final forecast = _parse(json);
      if (forecast == null) return saved;
      if (user != null) unawaited(_cache.write(user, key, json));
      return forecast;
    } catch (_) {
      return saved;
    }
  }

  static CityForecast? _parse(Object? json) {
    try {
      final m = json as Map;
      return CityForecast.fromJson(Map<String, dynamic>.from(m['forecast'] as Map), DateTime.parse(m['at'] as String));
    } catch (_) {
      return null;
    }
  }
}

final forecastsProvider = Provider<Forecasts>((ref) => Forecasts(ref.watch(offlineCacheProvider)));

typedef Spot = ({double lat, double lng});

/// The forecast at a city, kept up to date while a screen shows it.
final cityForecastProvider = FutureProvider.autoDispose.family<CityForecast?, Spot>((ref, spot) async {
  Timer? again;
  ref.onDispose(() => again?.cancel());
  final forecast = await ref.watch(forecastsProvider).read(spot.lat, spot.lng, user: ref.watch(currentUserIdProvider));
  if (!ref.mounted) return forecast;
  final age = forecast == null ? null : DateTime.now().difference(forecast.fetchedAt);
  // Asked again when it gets old; sooner when this try failed.
  final wait = age == null || age.isNegative || age >= Forecasts.fresh ? const Duration(minutes: 10) : Forecasts.fresh - age;
  again = Timer(wait, ref.invalidateSelf);
  return forecast;
});

/// The clock, for telling whether a trip is near enough to have a forecast. Fixed in tests.
final weatherClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// The trip's weather, for the days a forecast reaches. Empty while it loads, and when there is
/// none: screens then just leave the weather out.
final tripWeatherProvider = Provider.autoDispose.family<TripWeather, String>((ref, tripId) {
  final trip = ref.watch(tripDataProvider(tripId)).value?.trip;
  if (trip == null) return TripWeather.none;
  final today = _dateOf(ref.watch(weatherClockProvider)());
  // A day of slack on both sides, for a phone in another time zone.
  if (daysBetween(today, trip.startDate) > forecastReach + 1 || daysBetween(trip.endDate, today) > 1) return TripWeather.none;
  final stays = ref.watch(staysProvider(tripId)).value ?? const <Stay>[];
  return TripWeather(
    trip: trip,
    stays: stays,
    forecasts: [for (final c in trip.cities) ref.watch(cityForecastProvider((lat: c.lat, lng: c.lng))).value],
  );
});

/// Puts the cities' forecasts on the trip's days and stops.
class TripWeather {
  const TripWeather({required this.trip, required this.stays, required this.forecasts});

  static const none = TripWeather(trip: null, stays: [], forecasts: []);

  final Trip? trip;
  final List<Stay> stays;

  /// One for each of [Trip.cities].
  final List<CityForecast?> forecasts;

  bool get isEmpty => forecasts.every((f) => f == null);

  /// The city we sleep in on the night that starts on [night]: its hotel's, else the last hotel's
  /// before it, else the trip's first.
  int _cityOfNight(DateTime night) {
    final count = trip!.cities.length;
    bool known(Stay s) => s.isHotel && s.stopIndex != null && s.stopIndex! >= 0 && s.stopIndex! < count;
    final hotels = stays.where(known).toList()..sort((a, b) => a.checkIn.compareTo(b.checkIn));
    return (hotels.where((s) => s.coversNight(night)).firstOrNull ?? hotels.where((s) => s.checkIn.isBefore(night)).lastOrNull)?.stopIndex ?? 0;
  }

  /// The day's cities in order: where we wake up, then where we sleep if that is elsewhere.
  List<int> _citiesOn(DateTime day) {
    final t = trip;
    if (t == null || t.cities.isEmpty) return const [];
    final morning = _cityOfNight(sameDay(day, t.startDate) ? day : _addDays(day, -1));
    final night = sameDay(day, t.endDate) ? morning : _cityOfNight(day);
    return [morning, if (night != morning) night];
  }

  /// The day's weather in each of its cities. One city on most days, two on a day that moves on.
  List<({TripCity city, DayWeather weather})> on(DateTime day) => [
    for (final i in _citiesOn(day))
      if (forecasts[i]?.on(day) case final w?) (city: trip!.cities[i], weather: w),
  ];

  /// The weather in the city we sleep in, which stands for the whole day.
  DayWeather? day(DateTime day) => on(day).lastOrNull?.weather;

  /// The day [now] is in, in the city we are in by then: the next one from noon on a day that moves.
  DayWeather? at(DateTime now) {
    final all = on(_dateOf(now));
    return (now.hour < 12 ? all.firstOrNull : all.lastOrNull)?.weather;
  }

  /// When the day's forecast was fetched.
  DateTime? fetchedFor(DateTime day) => _citiesOn(day).map((i) => forecasts[i]?.fetchedAt).nonNulls.firstOrNull;

  /// The weather during a stop from [start] to [end]. Null for a stop with no time, and for one
  /// without a location on a day in two cities, since there is no telling which it is in.
  StopWeather? during(TripData data, ItineraryItem item, DateTime? start, DateTime? end) {
    if (start == null) return null;
    final cities = _citiesOn(item.day);
    if (cities.isEmpty) return null;
    var city = cities.first;
    if (cities.length > 1) {
      final place = data.place(item.placeId);
      if (place == null || !place.hasLocation) return null;
      double away(int i) {
        final c = trip!.cities[i];
        final (dy, dx) = (c.lat - place.lat!, c.lng - place.lng!);
        return dy * dy + dx * dx;
      }

      city = cities.reduce((a, b) => away(b) < away(a) ? b : a);
    }
    final weather = forecasts[city]?.on(item.day);
    final first = weather?.at(start.hour);
    if (weather == null || first == null) return null;
    final until = end ?? start.add(const Duration(hours: 1));
    final hours = [
      for (final h in weather.hours)
        if (h.hour == start.hour || (h.hour > start.hour && DateTime(start.year, start.month, start.day, h.hour).isBefore(until))) h,
    ];
    final wet = hours.where((h) => h.wet).toList();
    return StopWeather(temp: first.temp, sky: first.sky, night: first.night, wet: wet.isEmpty ? null : _worst(wet), chance: _most(hours));
  }
}
