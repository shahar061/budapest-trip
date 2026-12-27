/// Rows from the shared Supabase schema (supabase/migrations), as the mobile app reads them.
library;

import '../../l10n/app_localizations.dart';

DateTime _date(String s) => DateTime.parse(s);

typedef TripCity = ({String name, double lat, double lng});

class Trip {
  const Trip({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    this.destination,
    this.lat,
    this.lng,
    this.localCurrency = 'EUR',
    this.homeCurrency = 'ILS',
    this.stops = const [],
    this.stopSpots = const [],
    this.countryCodes = const [],
    this.createdBy,
  });

  factory Trip.fromJson(Map<String, dynamic> j) => Trip(
    id: j['id'] as String,
    name: j['name'] as String,
    startDate: _date(j['start_date'] as String),
    endDate: _date(j['end_date'] as String),
    destination: j['destination'] as String?,
    lat: (j['lat'] as num?)?.toDouble(),
    lng: (j['lng'] as num?)?.toDouble(),
    localCurrency: j['local_currency'] as String? ?? 'EUR',
    homeCurrency: j['home_currency'] as String? ?? 'ILS',
    stops: [
      for (final s in (j['stops'] as List?) ?? const [])
        if (s is Map && s['destination'] is String) s['destination'] as String,
    ],
    stopSpots: [
      for (final s in (j['stops'] as List?) ?? const [])
        if (s is Map && s['destination'] is String)
          s['lat'] is num && s['lng'] is num ? (lat: (s['lat'] as num).toDouble(), lng: (s['lng'] as num).toDouble()) : null,
    ],
    countryCodes: {
      for (final s in (j['stops'] as List?) ?? const [])
        if (s is Map && s['countryCode'] is String) s['countryCode'] as String,
    }.toList(),
    createdBy: j['created_by'] as String?,
  );

  static const columns = 'id, name, start_date, end_date, destination, lat, lng, local_currency, home_currency, stops, created_by';

  final String id;
  final String name;
  final DateTime startDate;
  final DateTime endDate;
  final String? destination;

  /// The (first) destination's center.
  final double? lat;
  final double? lng;

  /// ISO 4217 codes: the destination's money, and the one totals are shown in.
  final String localCurrency;
  final String homeCurrency;

  /// The route's cities in order (`trips.stops`); empty for trips from before cities existed.
  final List<String> stops;

  /// Where each of [stops] is, when known.
  final List<({double lat, double lng})?> stopSpots;

  /// The route's cities with their locations, in the order of [stops] (a stay's stop index points
  /// into it). One city, the destination, for trips from before cities existed. Empty when a
  /// location is missing.
  List<TripCity> get cities {
    if (stops.isEmpty) return [if (lat != null && lng != null) (name: destination ?? name, lat: lat!, lng: lng!)];
    final all = [
      for (final (i, name) in stops.indexed)
        if (stopSpots.elementAtOrNull(i) case final at?) (name: name, lat: at.lat, lng: at.lng),
    ];
    return all.length == stops.length ? all : const [];
  }

  /// The route's countries, each once, in route order ("HU", "AT").
  final List<String> countryCodes;

  /// Who created the trip: the one person who can delete it (everyone else leaves it). Null in a
  /// copy saved on the phone before this was read.
  final String? createdBy;

  /// Every day of the trip, in order.
  List<DateTime> get days => [for (var d = startDate; !d.isAfter(endDate); d = DateTime(d.year, d.month, d.day + 1)) d];
}

/// A trip in "Recently deleted": its creator can restore it until [purgeAt], when it goes for good.
class DeletedTrip {
  const DeletedTrip({required this.trip, required this.deletedAt, required this.purgeAt});

  factory DeletedTrip.fromJson(Map<String, dynamic> j) => DeletedTrip(
    trip: Trip.fromJson(j),
    deletedAt: DateTime.parse(j['deleted_at'] as String).toLocal(),
    purgeAt: DateTime.parse(j['purge_at'] as String).toLocal(),
  );

  final Trip trip;
  final DateTime deletedAt;
  final DateTime purgeAt;

  /// Whole days since it was deleted: 0 today.
  int daysAgo(DateTime now) => now.difference(deletedAt).inDays.clamp(0, 30);

  /// Days until it is deleted for good, at least 1 while it is still listed.
  int daysLeft(DateTime now) => (purgeAt.difference(now).inHours / 24).ceil().clamp(1, 30);
}

enum PlaceCategory {
  food,
  baths,
  sight,
  market,
  shopping,
  nightlife,
  other;

  String label(AppLocalizations l10n) => switch (this) {
    food => l10n.catFood,
    baths => l10n.catBaths,
    sight => l10n.catSight,
    market => l10n.catMarket,
    shopping => l10n.catShopping,
    nightlife => l10n.catNightlife,
    other => l10n.other,
  };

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
    this.sourceVideoId,
    this.addedBy,
    this.addedAt,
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
    sourceVideoId: j['source_video_id'] as String?,
    addedBy: j['created_by'] as String?,
    addedAt: DateTime.tryParse(j['created_at'] as String? ?? ''),
  );

  static const columns =
      'id, name, category, address, source, price, lat, lng, notes, url, source_video_id, created_by, created_at';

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

  /// The import (video, article or pasted text) it came from.
  final String? sourceVideoId;

  /// Who added it; null when it isn't known.
  final String? addedBy;
  final DateTime? addedAt;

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

  String platformLabel(AppLocalizations l10n) => switch (platform) {
    'tiktok' => l10n.srcTiktok,
    'instagram' => l10n.srcInstagram,
    'article' => l10n.srcArticle,
    'text' => l10n.srcText,
    'upload' => l10n.srcVideo,
    _ => l10n.srcLink,
  };

  /// What the button to the original post or article says. Null when there is nothing to open.
  String? openLabel(AppLocalizations l10n) => url == null
      ? null
      : switch (platform) {
          'tiktok' => l10n.srcWatchTiktok,
          'instagram' => l10n.srcWatchInstagram,
          'article' => l10n.srcReadArticle,
          'text' || 'upload' => null,
          _ => l10n.srcOpenLink,
        };

  String statusLabel(AppLocalizations l10n) => switch (status) {
    'queued' => l10n.importQueued,
    'downloading' => isText ? l10n.importReadingArticle : l10n.importDownloading,
    'transcribing' => l10n.importListening,
    'extracting' => l10n.importFinding,
    'ready' => l10n.importReady,
    'failed' => l10n.importFailed,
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
    this.placeId,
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
    placeId: j['place_id'] as String?,
  );

  static const columns = 'id, video_id, name, matched_name, category, quote, address, lat, lng, status, place_id, created_at';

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

  /// The pool place it became or joined, once accepted.
  final String? placeId;

  String get displayName => matchedName ?? name;
  bool get accepted => status == 'accepted';
}

enum TravelMode {
  walk,
  transit,
  car;

  String label(AppLocalizations l10n) => switch (this) {
    walk => l10n.modeWalk,
    transit => l10n.modeTransit,
    car => l10n.modeCar,
  };

  static TravelMode? parse(String? s) => values.where((m) => m.name == s).firstOrNull;
}

/// The parts לו״ז splits a day into.
enum DayPart {
  morning(9 * 60),
  noon(12 * 60),
  evening(17 * 60);

  const DayPart(this.usual);

  /// When a stop dropped here starts, if nothing before it says otherwise. Minutes since midnight.
  final int usual;

  /// The part a stop starting at [minutes] since midnight is in.
  static DayPart at(int minutes) => minutes < noon.usual ? morning : minutes < evening.usual ? noon : evening;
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
    this.notes,
    this.travelMode,
    this.details = const {},
    this.addedBy,
    this.addedAt,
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
    notes: j['notes'] as String?,
    travelMode: TravelMode.parse(j['travel_mode'] as String?),
    // Missing from copies kept offline by an older version.
    details: Map<String, dynamic>.from(j['details'] as Map? ?? const {}),
    addedBy: j['created_by'] as String?,
    addedAt: DateTime.tryParse(j['created_at'] as String? ?? ''),
  );

  static const columns = 'id, day, start_time, duration_minutes, sort_order, kind, place_id, title, notes, travel_mode, details, created_by, created_at';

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

  /// Details of a hand-written item.
  final String? notes;

  /// How to get here from the stop before. Null: the app picks.
  final TravelMode? travelMode;

  /// Free-form extras.
  final Map<String, dynamic> details;

  /// Who added it; null when it isn't known.
  final String? addedBy;
  final DateTime? addedAt;

  /// The part of the day a stop without a time was put in, if it was.
  DayPart? get dayPart => DayPart.values.asNameMap()[details['day_part']];

  /// [startTime] and [durationMinutes] take a function, so that they can be set to null.
  ItineraryItem copyWith({
    DateTime? day,
    double? sortOrder,
    String? Function()? startTime,
    int? Function()? durationMinutes,
    DayPart? dayPart,
  }) => ItineraryItem(
    id: id,
    day: day ?? this.day,
    sortOrder: sortOrder ?? this.sortOrder,
    kind: kind,
    startTime: startTime == null ? this.startTime : startTime(),
    durationMinutes: durationMinutes == null ? this.durationMinutes : durationMinutes(),
    placeId: placeId,
    title: title,
    notes: notes,
    travelMode: travelMode,
    details: dayPart == null ? details : {...details, 'day_part': dayPart.name},
    addedBy: addedBy,
    addedAt: addedAt,
  );
}

/// Everything one trip's screens need.
class TripData {
  const TripData({required this.trip, required this.places, required this.items});

  final Trip trip;
  final List<Place> places;
  final List<ItineraryItem> items;

  Place? place(String? id) => id == null ? null : places.where((p) => p.id == id).firstOrNull;

  /// The schedule stops that point at a place, first day first.
  List<ItineraryItem> itemsFor(String placeId) =>
      items.where((i) => i.placeId == placeId).toList()..sort((a, b) => a.day.compareTo(b.day));

  String itemTitle(ItineraryItem item) => item.title ?? place(item.placeId)?.name ?? '';

  /// Where a new stop goes: after the day's last one, as the web app does.
  double nextSortOrder(DateTime day) {
    final list = itemsOn(day);
    return list.isEmpty ? 1000 : list.last.sortOrder + 1000;
  }

  /// Where a stop that starts at [start] ("HH:MM") goes: after the last timed stop that starts by
  /// then, or before the first later one. Without a time, or on a day with no times, it goes last.
  /// [moving] is the stop being moved, if it's already on the schedule.
  double sortOrderAt(DateTime day, String? start, {String? moving}) {
    final list = itemsOn(day).where((i) => i.id != moving).toList();
    if (list.isEmpty) return 1000;
    // "HH:MM" compares as text.
    var at = list.length;
    if (start != null) {
      final before = list.lastIndexWhere((i) => i.startTime != null && i.startTime!.compareTo(start) <= 0);
      final after = list.indexWhere((i) => i.startTime != null);
      if (before >= 0) {
        at = before + 1;
      } else if (after >= 0) {
        at = after;
      }
    }
    if (at == 0) return list.first.sortOrder - 1000;
    if (at == list.length) return list.last.sortOrder + 1000;
    return (list[at - 1].sortOrder + list[at].sortOrder) / 2;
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

/// Someone who is, or was, on the trip (a row of `trip_travelers`).
class Member {
  const Member({
    required this.userId,
    this.displayName,
    this.accountName,
    this.email,
    this.organizer = false,
    this.joinedAt,
    this.removedAt,
    this.accountDeleted = false,
  });

  factory Member.fromJson(Map<String, dynamic> j) => Member(
    userId: j['user_id'] as String,
    displayName: j['display_name'] as String?,
    accountName: j['account_name'] as String?,
    email: j['email'] as String?,
    organizer: j['is_organizer'] as bool? ?? false,
    joinedAt: DateTime.tryParse(j['created_at'] as String? ?? ''),
    removedAt: DateTime.tryParse(j['removed_at'] as String? ?? ''),
    accountDeleted: j['account_deleted'] as bool? ?? false,
  );

  final String userId;

  /// The name chosen for this trip, if any.
  final String? displayName;

  /// The name on their Google or Apple account.
  final String? accountName;
  final String? email;

  /// Runs the trip: removes travelers, and deletes the trip.
  final bool organizer;
  final DateTime? joinedAt;

  /// Set once they left or were removed. They stay listed so past expenses keep a name.
  final DateTime? removedAt;

  /// They deleted their account, so nothing says who they were.
  final bool accountDeleted;

  bool get active => removedAt == null;

  /// The trip name, else the account's, else the start of the email. Null when all are missing.
  String? get name =>
      [displayName, accountName, email?.split('@').first].nonNulls.map((s) => s.trim()).where((s) => s.isNotEmpty).firstOrNull;

  /// [name], or what to call someone without one.
  String label(AppLocalizations l10n) => name ?? (accountDeleted ? l10n.travelerDeleted : l10n.travelerNoName);
}

/// An email invited to the trip that has not joined (`trip_invites`).
class TripInvite {
  const TripInvite({required this.email, this.declined = false});

  factory TripInvite.fromJson(Map<String, dynamic> j) => TripInvite(email: j['email'] as String, declined: j['declined_at'] != null);

  final String email;

  /// They said no. Inviting them again asks again.
  final bool declined;
}

enum ExpenseCategory {
  food,
  attractions,
  transport,
  shopping,
  lodging,
  other;

  String label(AppLocalizations l10n) => switch (this) {
    food => l10n.catFood,
    attractions => l10n.expAttractions,
    transport => l10n.expTransport,
    shopping => l10n.expShopping,
    lodging => l10n.expLodging,
    other => l10n.other,
  };

  static ExpenseCategory parse(String? s) => values.firstWhere((c) => c.name == s, orElse: () => other);
}

/// A row of `expenses`. Each row keeps the exchange rate of its day, so totals never drift.
class Expense {
  const Expense({
    required this.id,
    required this.amount,
    required this.currency,
    required this.rateToHome,
    required this.category,
    required this.paidBy,
    required this.spentOn,
    required this.isShared,
    required this.createdAt,
    this.description,
    this.placeId,
    this.itineraryItemId,
    this.stayId,
    this.pending = false,
  });

  factory Expense.fromJson(Map<String, dynamic> j) => Expense(
    id: j['id'] as String,
    // numeric columns can arrive as strings.
    amount: num.parse('${j['amount']}').toDouble(),
    currency: j['currency'] as String,
    rateToHome: num.parse('${j['rate_to_home']}').toDouble(),
    category: ExpenseCategory.parse(j['category'] as String?),
    paidBy: j['paid_by'] as String,
    spentOn: _date(j['spent_on'] as String),
    isShared: j['is_shared'] as bool? ?? true,
    createdAt: DateTime.parse(j['created_at'] as String),
    description: j['description'] as String?,
    placeId: j['place_id'] as String?,
    itineraryItemId: j['itinerary_item_id'] as String?,
    stayId: j['stay_id'] as String?,
  );

  static const columns =
      'id, amount, currency, rate_to_home, category, description, paid_by, spent_on, place_id, itinerary_item_id, stay_id, is_shared, created_at';

  final String id;
  final double amount;
  final String currency;

  /// One unit of [currency] in the trip's home currency, fixed when the expense was entered.
  final double rateToHome;
  final ExpenseCategory category;
  final String paidBy;
  final DateTime spentOn;

  /// Paid for both, split 50/50. False: a personal expense of the payer.
  final bool isShared;
  final DateTime createdAt;
  final String? description;
  final String? placeId;
  final String? itineraryItemId;

  /// The hotel this payment is for, set by the web app's stays tab.
  final String? stayId;

  /// Added on this phone without signal and not saved yet; [rateToHome] is an estimate until then.
  final bool pending;

  /// The amount in the trip's home currency, to the cent.
  double get home => (amount * rateToHome * 100).roundToDouble() / 100;
}

enum DocumentKind {
  flight,
  lodging,
  ticket,
  insurance,
  passport,
  other;

  /// The group's name, as the wallet shows it.
  String label(AppLocalizations l10n) => switch (this) {
    flight => l10n.docFlights,
    lodging => l10n.docLodging,
    ticket => l10n.docTickets,
    insurance => l10n.docInsurance,
    passport => l10n.docPassports,
    other => l10n.other,
  };

  /// One document of this kind.
  String one(AppLocalizations l10n) => switch (this) {
    flight => l10n.docFlight,
    lodging => l10n.docLodging,
    ticket => l10n.docTicket,
    insurance => l10n.docInsurance,
    passport => l10n.docPassport,
    other => l10n.docOne,
  };

  static DocumentKind parse(String? s) => values.firstWhere((k) => k.name == s, orElse: () => other);
}

/// A row of `documents`. The file lives in the private `documents` bucket at [storagePath].
class TripDocument {
  const TripDocument({
    required this.id,
    required this.kind,
    required this.title,
    required this.storagePath,
    required this.createdAt,
    this.mimeType,
    this.sizeBytes,
    this.relevantOn,
    this.itineraryItemId,
    this.stayId,
    this.isSensitive = false,
    this.availableOffline = false,
    this.uploadedBy,
  });

  factory TripDocument.fromJson(Map<String, dynamic> j) => TripDocument(
    id: j['id'] as String,
    kind: DocumentKind.parse(j['kind'] as String?),
    title: j['title'] as String,
    storagePath: j['storage_path'] as String,
    createdAt: DateTime.parse(j['created_at'] as String),
    mimeType: j['mime_type'] as String?,
    sizeBytes: (j['size_bytes'] as num?)?.toInt(),
    relevantOn: j['relevant_on'] == null ? null : _date(j['relevant_on'] as String),
    itineraryItemId: j['itinerary_item_id'] as String?,
    stayId: j['stay_id'] as String?,
    isSensitive: j['is_sensitive'] as bool? ?? false,
    availableOffline: j['available_offline'] as bool? ?? false,
    uploadedBy: j['uploaded_by'] as String?,
  );

  static const columns =
      'id, kind, title, storage_path, mime_type, size_bytes, relevant_on, itinerary_item_id, stay_id, is_sensitive, available_offline, uploaded_by, created_at';

  final String id;
  final DocumentKind kind;
  final String title;
  final String storagePath;
  final DateTime createdAt;
  final String? mimeType;
  final int? sizeBytes;
  final DateTime? relevantOn;
  final String? itineraryItemId;
  final String? stayId;

  /// A passport and the like: hidden until tapped.
  final bool isSensitive;

  /// Shared flag: every phone on the trip keeps a copy for use without signal.
  final bool availableOffline;

  /// Null when it isn't known.
  final String? uploadedBy;

  bool get isImage => mimeType?.startsWith('image/') ?? false;
  bool get isPdf => mimeType == 'application/pdf' || storagePath.toLowerCase().endsWith('.pdf');

  TripDocument copyWith({bool? availableOffline}) => TripDocument(
    id: id,
    kind: kind,
    title: title,
    storagePath: storagePath,
    createdAt: createdAt,
    mimeType: mimeType,
    sizeBytes: sizeBytes,
    relevantOn: relevantOn,
    itineraryItemId: itineraryItemId,
    stayId: stayId,
    isSensitive: isSensitive,
    availableOffline: availableOffline ?? this.availableOffline,
    uploadedBy: uploadedBy,
  );
}

enum StayPayment {
  paid,
  atProperty;

  String label(AppLocalizations l10n) => switch (this) {
    paid => l10n.payPaid,
    atProperty => l10n.payAtProperty,
  };

  String get db => this == paid ? 'paid' : 'at_property';

  static StayPayment? parse(String? s) => switch (s) {
    'paid' => paid,
    'at_property' => atProperty,
    _ => null,
  };
}

/// Where people usually book; the form offers these and takes anything else (as the web app).
List<String> stayProviders(AppLocalizations l10n) => ['Booking.com', 'Airbnb', 'Expedia', 'Hotels.com', 'Agoda', l10n.stayDirect];

/// A row of `stays`: a booked hotel, or a night on the way ('transit'). It covers the nights from
/// [checkIn] up to, not including, [checkOut].
class Stay {
  const Stay({
    required this.id,
    required this.name,
    required this.checkIn,
    required this.checkOut,
    required this.createdAt,
    this.kind = 'hotel',
    this.stopIndex,
    this.address,
    this.lat,
    this.lng,
    this.checkInTime,
    this.checkOutTime,
    this.confirmation,
    this.provider,
    this.url,
    this.phone,
    this.price,
    this.currency,
    this.payment,
    this.freeCancelUntil,
    this.notes,
    this.addedBy,
  });

  factory Stay.fromJson(Map<String, dynamic> j) => Stay(
    id: j['id'] as String,
    kind: j['kind'] as String? ?? 'hotel',
    name: j['name'] as String,
    stopIndex: j['stop_index'] as int?,
    address: j['address'] as String?,
    lat: (j['lat'] as num?)?.toDouble(),
    lng: (j['lng'] as num?)?.toDouble(),
    checkIn: _date(j['check_in'] as String),
    checkOut: _date(j['check_out'] as String),
    checkInTime: (j['check_in_time'] as String?)?.substring(0, 5),
    checkOutTime: (j['check_out_time'] as String?)?.substring(0, 5),
    confirmation: j['confirmation'] as String?,
    provider: j['provider'] as String?,
    url: j['url'] as String?,
    phone: j['phone'] as String?,
    price: j['price'] == null ? null : num.parse('${j['price']}').toDouble(),
    currency: j['currency'] as String?,
    payment: StayPayment.parse(j['payment'] as String?),
    freeCancelUntil: j['free_cancel_until'] == null ? null : _date(j['free_cancel_until'] as String),
    notes: j['notes'] as String?,
    addedBy: j['created_by'] as String?,
    createdAt: DateTime.parse(j['created_at'] as String),
  );

  static const columns =
      'id, kind, name, stop_index, address, lat, lng, check_in, check_out, check_in_time, check_out_time, confirmation, provider, url, phone, price, currency, payment, free_cancel_until, notes, created_by, created_at';

  final String id;

  /// hotel, or transit for a night on a flight, train or bus.
  final String kind;
  final String name;

  /// Which of the trip's cities ([Trip.stops]) it is in.
  final int? stopIndex;
  final String? address;
  final double? lat;
  final double? lng;
  final DateTime checkIn;
  final DateTime checkOut;

  /// "HH:MM".
  final String? checkInTime;
  final String? checkOutTime;
  final String? confirmation;
  final String? provider;
  final String? url;
  final String? phone;

  /// The whole stay's price, in [currency].
  final double? price;
  final String? currency;
  final StayPayment? payment;
  final DateTime? freeCancelUntil;
  final String? notes;

  /// Null when it isn't known.
  final String? addedBy;
  final DateTime createdAt;

  bool get isHotel => kind == 'hotel';
  bool get hasLocation => lat != null && lng != null;
  int get nights => DateTime.utc(
    checkOut.year,
    checkOut.month,
    checkOut.day,
  ).difference(DateTime.utc(checkIn.year, checkIn.month, checkIn.day)).inDays;

  /// Whether it covers the night that starts on [day].
  bool coversNight(DateTime day) => !day.isBefore(checkIn) && day.isBefore(checkOut);
}

/// One night of the trip and the stays that cover it. Two hotels on one night is a double booking.
class NightCover {
  const NightCover(this.night, this.stays);
  final DateTime night;
  final List<Stay> stays;

  Stay? get hotel => stays.where((s) => s.isHotel).firstOrNull;
}

/// The trip's nights (every day but the last) and who covers each.
List<NightCover> nightCoverage(Trip trip, List<Stay> stays) {
  final days = trip.days;
  return [
    for (final night in days.take(days.length - 1))
      NightCover(night, stays.where((s) => s.coversNight(night)).toList()),
  ];
}
