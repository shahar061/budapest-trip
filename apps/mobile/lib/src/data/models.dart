/// Rows from the shared Supabase schema (supabase/migrations), as the mobile app reads them.
library;

DateTime _date(String s) => DateTime.parse(s);

class Trip {
  const Trip({required this.id, required this.name, required this.startDate, required this.endDate, this.destination});

  factory Trip.fromJson(Map<String, dynamic> j) => Trip(
        id: j['id'] as String,
        name: j['name'] as String,
        startDate: _date(j['start_date'] as String),
        endDate: _date(j['end_date'] as String),
        destination: j['destination'] as String?,
      );

  static const columns = 'id, name, start_date, end_date, destination';

  final String id;
  final String name;
  final DateTime startDate;
  final DateTime endDate;
  final String? destination;

  /// Every day of the trip, in order.
  List<DateTime> get days => [
        for (var d = startDate; !d.isAfter(endDate); d = DateTime(d.year, d.month, d.day + 1)) d,
      ];
}

enum PlaceCategory {
  food('אוכל'),
  baths('מרחצאות'),
  sight('אטרקציות'),
  market('שווקים'),
  shopping('קניות'),
  nightlife('ברים'),
  other('אחר');

  const PlaceCategory(this.label);
  final String label;

  static PlaceCategory parse(String? s) => values.firstWhere((c) => c.name == s, orElse: () => other);
}

class Place {
  const Place({required this.id, required this.name, required this.category, this.address, this.source, this.price});

  factory Place.fromJson(Map<String, dynamic> j) => Place(
        id: j['id'] as String,
        name: j['name'] as String,
        category: PlaceCategory.parse(j['category'] as String?),
        address: j['address'] as String?,
        source: j['source'] as String?,
        price: j['price'] as String?,
      );

  static const columns = 'id, name, category, address, source, price, created_at';

  final String id;
  final String name;
  final PlaceCategory category;
  final String? address;

  /// manual, video, suggestion or article.
  final String? source;
  final String? price;
}

enum TravelMode {
  walk('הליכה'),
  transit('תחב״צ'),
  car('רכב');

  const TravelMode(this.label);
  final String label;

  static TravelMode? parse(String? s) => values.where((m) => m.name == s).firstOrNull;
}

class ItineraryItem {
  const ItineraryItem({
    required this.id,
    required this.day,
    required this.sortOrder,
    required this.kind,
    this.startTime,
    this.durationMinutes,
    this.placeId,
    this.title,
    this.travelMode,
  });

  factory ItineraryItem.fromJson(Map<String, dynamic> j) => ItineraryItem(
        id: j['id'] as String,
        day: _date(j['day'] as String),
        sortOrder: (j['sort_order'] as num).toDouble(),
        kind: j['kind'] as String,
        startTime: (j['start_time'] as String?)?.substring(0, 5),
        durationMinutes: j['duration_minutes'] as int?,
        placeId: j['place_id'] as String?,
        title: j['title'] as String?,
        travelMode: TravelMode.parse(j['travel_mode'] as String?),
      );

  static const columns = 'id, day, start_time, duration_minutes, sort_order, kind, place_id, title, travel_mode';

  final String id;
  final DateTime day;
  final double sortOrder;

  /// place, flight, lodging, transport or note.
  final String kind;

  /// "HH:MM", local to the trip.
  final String? startTime;
  final int? durationMinutes;
  final String? placeId;
  final String? title;

  /// How to get here from the stop before. Null: the app picks.
  final TravelMode? travelMode;
}

/// Everything one trip's screens need.
class TripData {
  const TripData({required this.trip, required this.places, required this.items});

  final Trip trip;
  final List<Place> places;
  final List<ItineraryItem> items;

  Place? place(String? id) => id == null ? null : places.where((p) => p.id == id).firstOrNull;

  String itemTitle(ItineraryItem item) => item.title ?? place(item.placeId)?.name ?? '';

  List<ItineraryItem> itemsOn(DateTime day) {
    final list = items.where((i) => _sameDay(i.day, day)).toList();
    // Timed items by time; untimed ones keep their place in the day's order.
    list.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return list;
  }
}

bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
bool sameDay(DateTime a, DateTime b) => _sameDay(a, b);
