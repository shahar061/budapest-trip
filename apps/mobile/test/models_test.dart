import 'package:flutter_test/flutter_test.dart';
import 'package:trips/src/data/models.dart';
import 'package:trips/src/today/today_screen.dart';

import 'helpers.dart';

void main() {
  test('a trip lists every day, both ends included', () {
    expect(trip.days.map((d) => d.day), [13, 14, 15, 16, 17]);
  });

  test('items parse from Supabase rows', () {
    final item = ItineraryItem.fromJson({
      'id': 'x',
      'day': '2027-03-14',
      'start_time': '13:30:00',
      'duration_minutes': 120,
      'sort_order': 2,
      'kind': 'place',
      'place_id': 'p2',
      'title': null,
      'travel_mode': 'transit',
    });
    expect(item.startTime, '13:30');
    expect(item.travelMode, TravelMode.transit);
    expect(item.day, DateTime(2027, 3, 14));
  });

  test('an unknown category or travel mode does not break parsing', () {
    expect(PlaceCategory.parse('spa'), PlaceCategory.other);
    expect(TravelMode.parse('bike'), isNull);
  });

  test('a day lists its own items in order, titled by their place', () {
    final day = tripData.itemsOn(DateTime(2027, 3, 14));
    expect(day.map(tripData.itemTitle), ['מצודת הדייגים', 'מרחצאות סצ׳ני', 'סימפלה קרט']);
    expect(tripData.itemTitle(tripData.itemsOn(DateTime(2027, 3, 15)).single), 'סיור בפרלמנט');
  });

  test('durations read naturally', () {
    expect([45, 60, 90, 120, 150, 180].map((m) => formatDuration(he, m)), ['45 דק׳', 'שעה', 'שעה וחצי', 'שעתיים', '2.5 ש׳', '3 ש׳']);
  });
}
