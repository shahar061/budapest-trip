/// The trip countdown: four reminders before each trip, worked out from the trip and what is known
/// about it when they are scheduled. Pure, so it can be tested without a phone.
library;

import '../data/models.dart';

/// The four reminders, in the order they fire.
enum Countdown {
  week(daysBefore: 7, hour: 9, label: 'שבוע לפני', what: 'משימות פתוחות'),
  threeDays(daysBefore: 3, hour: 9, label: '3 ימים לפני', what: 'התקדמות באריזה'),
  dayBefore(daysBefore: 1, hour: 19, label: 'יום לפני', what: 'מזג אוויר ומסמכים'),
  tripDay(daysBefore: 0, hour: 7, label: 'ביום הטיול', what: 'הלו״ז של היום');

  const Countdown({required this.daysBefore, required this.hour, required this.label, required this.what});

  final int daysBefore;

  /// Phone time on that day.
  final int hour;
  final String label;

  /// What the reminder tells you, for the settings screen.
  final String what;

  /// When it fires for a trip that starts on [start], in the phone's own time.
  DateTime at(DateTime start) => DateTime(start.year, start.month, start.day - daysBefore, hour);
}

/// Where tapping a reminder takes you. A screen the app doesn't have falls back to the trip.
enum CountdownTarget { checklist, packing, stays, documents, today }

/// What is known about a trip when its reminders are written. Everything is optional: a missing
/// fact just leaves that sentence out.
class CountdownFacts {
  const CountdownFacts({this.openTasks, this.packed, this.toPack, this.stays = const [], this.documents, this.dayOne = const [], this.weather});

  /// Checklist tasks not done yet; null when the trip has no checklist.
  final int? openTasks;

  /// My packing list: ticked and total. Null when there is none.
  final int? packed;
  final int? toPack;

  final List<Stay> stays;
  final int? documents;

  /// The first day's stops that have a time, in order, as (time, name).
  final List<(String, String)> dayOne;

  /// The forecast for the first day, when it is close enough to have one.
  final Weather? weather;
}

class Weather {
  const Weather({required this.maxC, required this.minC, required this.code});

  final int maxC;
  final int minC;

  /// WMO weather code, as Open-Meteo gives it.
  final int code;

  String get words => switch (code) {
    0 => 'שמיים בהירים',
    1 || 2 => 'מעונן חלקית',
    3 => 'מעונן',
    45 || 48 => 'ערפל',
    51 || 53 || 55 || 56 || 57 => 'טפטוף',
    61 || 80 => 'גשם קל',
    63 || 65 || 66 || 67 || 81 || 82 => 'גשם',
    71 || 73 || 75 || 77 || 85 || 86 => 'שלג',
    95 || 96 || 99 => 'סופות רעמים',
    _ => 'מזג אוויר משתנה',
  };
}

/// One scheduled reminder.
class Reminder {
  const Reminder({
    required this.id,
    required this.tripId,
    required this.kind,
    required this.at,
    required this.title,
    required this.body,
    required this.target,
  });

  /// Stable for a trip and kind, so rescheduling replaces it.
  final int id;
  final String tripId;
  final Countdown kind;
  final DateTime at;
  final String title;
  final String body;
  final CountdownTarget target;

  /// What a tap carries back to the app.
  String get payload => '$tripId|${target.name}';

  /// The label of the button under the reminder on Android.
  String get action => switch (target) {
    CountdownTarget.checklist => 'פתח רשימה',
    CountdownTarget.packing => 'לאריזה',
    CountdownTarget.stays => 'ללינה',
    CountdownTarget.documents => 'למסמכים',
    CountdownTarget.today => 'לו״ז היום',
  };
}

/// "בבודפשט": the trip's place with the Hebrew "in".
String inPlace(Trip trip) => 'ב${trip.stops.isNotEmpty ? trip.stops.first : trip.destination ?? trip.name}';

/// A notification id from the trip and the kind: 31-bit, same on every run.
int reminderId(String tripId, Countdown kind) {
  var h = 0x811C9DC5;
  for (final c in tripId.codeUnits) {
    h = ((h ^ c) * 0x01000193) & 0x7FFFFFFF;
  }
  return ((h ~/ 4) * 4 + kind.index) & 0x7FFFFFFF;
}

/// The reminders still ahead for [trip] at [now], minus the kinds turned off.
List<Reminder> plan(Trip trip, CountdownFacts f, {required DateTime now, Set<Countdown> off = const {}}) => [
  for (final kind in Countdown.values)
    if (!off.contains(kind) && kind.at(trip.startDate).isAfter(now)) write(trip, kind, f),
];

/// The words of one reminder.
Reminder write(Trip trip, Countdown kind, CountdownFacts f) {
  final where = inPlace(trip);
  final (String title, String body, CountdownTarget target) = switch (kind) {
    Countdown.week => (
      'עוד שבוע $where',
      switch (f) {
        CountdownFacts(openTasks: final n?) when n > 1 => 'נשארו $n משימות ברשימה לפני הטיול.',
        CountdownFacts(openTasks: 1) => 'נשארה משימה אחת ברשימה לפני הטיול.',
        CountdownFacts(openTasks: 0) => 'כל המשימות ברשימה סגורות. כל הכבוד!',
        CountdownFacts(stays: []) => 'עוד אין לינה בטיול. זה הזמן לסגור מלון.',
        _ => 'זה הזמן לסגור את מה שנשאר לפני הטיול.',
      },
      f.openTasks != null ? CountdownTarget.checklist : (f.stays.isEmpty ? CountdownTarget.stays : CountdownTarget.today),
    ),
    Countdown.threeDays => (
      '3 ימים לטיסה, מתחילים לארוז',
      switch (f) {
        CountdownFacts(packed: final p?, toPack: final t?) when t > 0 && p >= t => 'כל הרשימה שלך כבר ארוזה.',
        CountdownFacts(packed: final p?, toPack: final t?) when t > 0 => 'ארזת $p מתוך $t פריטים.',
        _ => 'זה הזמן להוציא את המזוודה.',
      },
      f.toPack != null ? CountdownTarget.packing : CountdownTarget.today,
    ),
    Countdown.dayBefore => (
      'מחר טסים!',
      [
        if (f.weather case final w?) '$where מחר ${w.minC}°–${w.maxC}°, ${w.words}.',
        switch (f.documents) {
          null => 'כדאי לוודא שהדרכונים וכרטיסי הטיסה זמינים.',
          0 => 'כדאי לשמור את כרטיסי הטיסה והדרכונים במסמכים.',
          1 => 'מסמך אחד שמור במסמכים, גם בלי קליטה.',
          final n => '$n מסמכים שמורים במסמכים, גם בלי קליטה.',
        },
      ].join(' '),
      CountdownTarget.documents,
    ),
    Countdown.tripDay => ('היום זה קורה', _dayOne(trip, f), CountdownTarget.today),
  };
  return Reminder(id: reminderId(trip.id, kind), tripId: trip.id, kind: kind, at: kind.at(trip.startDate), title: title, body: body, target: target);
}

String _dayOne(Trip trip, CountdownFacts f) {
  final parts = <String>[];
  if (f.dayOne.isNotEmpty) {
    final (time, name) = f.dayOne.first;
    parts.add('$name ב־$time.');
  }
  final first = f.stays.where((s) => s.checkIn == trip.startDate).firstOrNull;
  if (first != null) {
    parts.add(first.checkInTime == null ? 'צ׳ק־אין ב${first.name}.' : 'צ׳ק־אין ב${first.name} מ־${first.checkInTime}.');
  }
  if (f.dayOne.length > 1) {
    final (time, name) = f.dayOne.last;
    parts.add('ואחר כך: $name ב־$time.');
  }
  return parts.isEmpty ? 'נסיעה טובה! הלו״ז של היום מחכה באפליקציה.' : parts.join(' ');
}
