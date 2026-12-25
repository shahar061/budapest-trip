import 'package:flutter/widgets.dart';
import 'package:trips/l10n/app_localizations.dart';
import 'package:trips/src/data/models.dart';

/// The app's words, for code that takes them.
final he = lookupAppLocalizations(const Locale('he'));
final en = lookupAppLocalizations(const Locale('en'));

final trip = Trip(
  id: 't1',
  name: 'בודפשט עם מיכל',
  startDate: DateTime(2027, 3, 13),
  endDate: DateTime(2027, 3, 17),
  destination: 'בודפשט',
);

final places = [
  const Place(id: 'p1', name: 'מצודת הדייגים', category: PlaceCategory.sight, lat: 47.5022, lng: 19.0348),
  const Place(id: 'p2', name: 'מרחצאות סצ׳ני', category: PlaceCategory.baths, source: 'video', lat: 47.5186, lng: 19.0823),
  const Place(id: 'p3', name: 'סימפלה קרט', category: PlaceCategory.nightlife, address: 'Kazinczy u. 14', lat: 47.4970, lng: 19.0633),
  const Place(id: 'p4', name: 'השוק הגדול', category: PlaceCategory.market, source: 'video'),
];

final items = [
  ItineraryItem(id: 'i1', day: DateTime(2027, 3, 14), sortOrder: 1, kind: 'place', placeId: 'p1', startTime: '09:30', durationMinutes: 90),
  ItineraryItem(id: 'i2', day: DateTime(2027, 3, 14), sortOrder: 2, kind: 'place', placeId: 'p2', startTime: '13:30', durationMinutes: 120, travelMode: TravelMode.transit),
  ItineraryItem(id: 'i3', day: DateTime(2027, 3, 14), sortOrder: 3, kind: 'place', placeId: 'p3', startTime: '20:00', travelMode: TravelMode.walk),
  ItineraryItem(id: 'i4', day: DateTime(2027, 3, 15), sortOrder: 1, kind: 'note', title: 'סיור בפרלמנט'),
];

final tripData = TripData(trip: trip, places: places, items: items);
