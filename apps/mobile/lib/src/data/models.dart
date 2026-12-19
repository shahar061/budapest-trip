/// Rows from the shared Supabase schema (supabase/migrations), as the mobile app reads them.
library;

DateTime _date(String s) => DateTime.parse(s);

class Trip {
  const Trip({required this.id, required this.name, required this.startDate, required this.endDate, this.destination, this.lat, this.lng});

  factory Trip.fromJson(Map<String, dynamic> j) => Trip(
    id: j['id'] as String,
    name: j['name'] as String,
    startDate: _date(j['start_date'] as String),
    endDate: _date(j['end_date'] as String),
    destination: j['destination'] as String?,
    lat: (j['lat'] as num?)?.toDouble(),
    lng: (j['lng'] as num?)?.toDouble(),
  );

  static const columns = 'id, name, start_date, end_date, destination, lat, lng';

  final String id;
  final String name;
  final DateTime startDate;
  final DateTime endDate;
  final String? destination;

  /// The (first) destination's center.
  final double? lat;
  final double? lng;

  /// Every day of the trip, in order.
  List<DateTime> get days => [for (var d = startDate; !d.isAfter(endDate); d = DateTime(d.year, d.month, d.day + 1)) d];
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
  const Place({
    required this.id,
    required this.name,
    required this.category,
    this.address,
    this.source,
    this.price,
    this.lat,
    this.lng,
    this.notes,
    this.url,
  });

  factory Place.fromJson(Map<String, dynamic> j) => Place(
    id: j['id'] as String,
    name: j['name'] as String,
    category: PlaceCategory.parse(j['category'] as String?),
    address: j['address'] as String?,
    source: j['source'] as String?,
    price: j['price'] as String?,
    lat: (j['lat'] as num?)?.toDouble(),
    lng: (j['lng'] as num?)?.toDouble(),
    notes: j['notes'] as String?,
    url: j['url'] as String?,
  );

  static const columns = 'id, name, category, address, source, price, lat, lng, notes, url, created_at';

  final String id;
  final String name;
  final PlaceCategory category;
  final String? address;

  /// manual, video, suggestion or article.
  final String? source;
  final String? price;
  final double? lat;
  final double? lng;
  final String? notes;
  final String? url;

  bool get hasLocation => lat != null && lng != null;
}

/// A place found by the web app's place search (HERE, then OpenStreetMap).
class PlaceMatch {
  const PlaceMatch({required this.name, required this.lat, required this.lng, this.address});

  factory PlaceMatch.fromJson(Map<String, dynamic> j) => PlaceMatch(
    name: j['name'] as String,
    address: j['address'] as String?,
    lat: (j['lat'] as num).toDouble(),
    lng: (j['lng'] as num).toDouble(),
  );

  final String name;
  final String? address;
  final double lat;
  final double lng;
}

/// A link, text or upload being read for places (`video_imports`).
class VideoImport {
  const VideoImport({
    required this.id,
    required this.status,
    required this.createdAt,
    this.url,
    this.platform,
    this.title,
    this.summary,
    this.error,
  });

  factory VideoImport.fromJson(Map<String, dynamic> j) => VideoImport(
    id: j['id'] as String,
    status: j['status'] as String,
    createdAt: DateTime.parse(j['created_at'] as String),
    url: j['url'] as String?,
    platform: j['platform'] as String?,
    title: j['title'] as String?,
    summary: j['summary'] as String?,
    error: j['error'] as String?,
  );

  static const columns = 'id, url, platform, status, title, summary, error, created_at';

  final String id;

  /// queued, downloading, transcribing, extracting, ready or failed.
  final String status;
  final DateTime createdAt;
  final String? url;

  /// tiktok, instagram, upload, article, text or other.
  final String? platform;
  final String? title;
  final String? summary;
  final String? error;

  bool get done => status == 'ready' || status == 'failed';
  bool get isText => platform == 'article' || platform == 'text';

  String get platformLabel => switch (platform) {
    'tiktok' => 'טיקטוק',
    'instagram' => 'אינסטגרם',
    'article' => 'כתבה',
    'text' => 'טקסט',
    'upload' => 'סרטון',
    _ => 'קישור',
  };

  String get statusLabel => switch (status) {
    'queued' => 'בתור',
    'downloading' => isText ? 'קוראים את הכתבה' : 'מורידים את הסרטון',
    'transcribing' => 'מקשיבים לסרטון',
    'extracting' => 'מחפשים מקומות',
    'ready' => 'מוכן',
    'failed' => 'נכשל',
    _ => status,
  };

  /// Rough progress for the steps, 0 to 1.
  double get progress => switch (status) {
    'queued' => 0.1,
    'downloading' => 0.3,
    'transcribing' => 0.55,
    'extracting' => 0.8,
    _ => 1,
  };
}

/// A place the model found in an import (`video_place_candidates`).
class Candidate {
  const Candidate({
    required this.id,
    required this.videoId,
    required this.name,
    required this.category,
    required this.status,
    this.matchedName,
    this.quote,
    this.address,
    this.lat,
    this.lng,
  });

  factory Candidate.fromJson(Map<String, dynamic> j) => Candidate(
    id: j['id'] as String,
    videoId: j['video_id'] as String,
    name: j['name'] as String,
    category: PlaceCategory.parse(j['category'] as String?),
    status: j['status'] as String,
    matchedName: j['matched_name'] as String?,
    quote: j['quote'] as String?,
    address: j['address'] as String?,
    lat: (j['lat'] as num?)?.toDouble(),
    lng: (j['lng'] as num?)?.toDouble(),
  );

  static const columns = 'id, video_id, name, matched_name, category, quote, address, lat, lng, status, created_at';

  final String id;
  final String videoId;
  final String name;
  final String? matchedName;
  final PlaceCategory category;
  final String? quote;
  final String? address;
  final double? lat;
  final double? lng;

  /// pending, accepted or rejected.
  final String status;

  String get displayName => matchedName ?? name;
  bool get accepted => status == 'accepted';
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

  /// Where a new stop goes: after the day's last one, as the web app does.
  double nextSortOrder(DateTime day) {
    final list = itemsOn(day);
    return list.isEmpty ? 1000 : list.last.sortOrder + 1000;
  }

  List<ItineraryItem> itemsOn(DateTime day) {
    final list = items.where((i) => _sameDay(i.day, day)).toList();
    // Timed items by time; untimed ones keep their place in the day's order.
    list.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return list;
  }
}

bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
bool sameDay(DateTime a, DateTime b) => _sameDay(a, b);

/// A date as Postgres `date` text.
String isoDay(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
