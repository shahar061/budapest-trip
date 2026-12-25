/// The trip countdown: four reminders before each trip, worked out from the trip and what is known
/// about it when they are scheduled. Pure, so it can be tested without a phone.
library;

import '../../l10n/app_localizations.dart';
import '../data/models.dart';

/// The four reminders, in the order they fire.
enum Countdown {
  week(daysBefore: 7, hour: 9),
  threeDays(daysBefore: 3, hour: 9),
  dayBefore(daysBefore: 1, hour: 19),
  tripDay(daysBefore: 0, hour: 7);

  const Countdown({required this.daysBefore, required this.hour});

  final int daysBefore;

  /// Phone time on that day.
  final int hour;

  String label(AppLocalizations l10n) => switch (this) {
    week => l10n.remWeek,
    threeDays => l10n.remThreeDays,
    dayBefore => l10n.remDayBefore,
    tripDay => l10n.remTripDay,
  };

  /// What the reminder tells you, for the settings screen.
  String what(AppLocalizations l10n) => switch (this) {
    week => l10n.remWeekWhat,
    threeDays => l10n.remThreeDaysWhat,
    dayBefore => l10n.remDayBeforeWhat,
    tripDay => l10n.remTripDayWhat,
  };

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

  String words(AppLocalizations l10n) => switch (code) {
    0 => l10n.remSkyClear,
    1 || 2 => l10n.remSkyPartly,
    3 => l10n.remSkyCloudy,
    45 || 48 => l10n.remSkyFog,
    51 || 53 || 55 || 56 || 57 => l10n.remSkyDrizzle,
    61 || 80 => l10n.remSkyLightRain,
    63 || 65 || 66 || 67 || 81 || 82 => l10n.remSkyRain,
    71 || 73 || 75 || 77 || 85 || 86 => l10n.remSkySnow,
    95 || 96 || 99 => l10n.remSkyStorm,
    _ => l10n.remSkyMixed,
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
  String action(AppLocalizations l10n) => switch (target) {
    CountdownTarget.checklist => l10n.remOpenList,
    CountdownTarget.packing => l10n.remOpenPacking,
    CountdownTarget.stays => l10n.remOpenStays,
    CountdownTarget.documents => l10n.remOpenDocuments,
    CountdownTarget.today => l10n.remOpenToday,
  };
}

/// "בודפשט": where the trip goes first.
String placeOf(Trip trip) => trip.stops.isNotEmpty ? trip.stops.first : trip.destination ?? trip.name;

/// A notification id from the trip and the kind: 31-bit, same on every run.
int reminderId(String tripId, Countdown kind) {
  var h = 0x811C9DC5;
  for (final c in tripId.codeUnits) {
    h = ((h ^ c) * 0x01000193) & 0x7FFFFFFF;
  }
  return ((h ~/ 4) * 4 + kind.index) & 0x7FFFFFFF;
}

/// The reminders still ahead for [trip] at [now], minus the kinds turned off.
List<Reminder> plan(AppLocalizations l10n, Trip trip, CountdownFacts f, {required DateTime now, Set<Countdown> off = const {}}) => [
  for (final kind in Countdown.values)
    if (!off.contains(kind) && kind.at(trip.startDate).isAfter(now)) write(l10n, trip, kind, f),
];

/// The words of one reminder.
Reminder write(AppLocalizations l10n, Trip trip, Countdown kind, CountdownFacts f) {
  final where = placeOf(trip);
  final (String title, String body, CountdownTarget target) = switch (kind) {
    Countdown.week => (
      l10n.remWeekTitle(where),
      switch (f) {
        CountdownFacts(openTasks: final n?) => l10n.remWeekTasks(n),
        CountdownFacts(stays: []) => l10n.remWeekNoStay,
        _ => l10n.remWeekOther,
      },
      f.openTasks != null ? CountdownTarget.checklist : (f.stays.isEmpty ? CountdownTarget.stays : CountdownTarget.today),
    ),
    Countdown.threeDays => (
      l10n.remPackTitle,
      switch (f) {
        CountdownFacts(packed: final p?, toPack: final t?) when t > 0 && p >= t => l10n.remPackAll,
        CountdownFacts(packed: final p?, toPack: final t?) when t > 0 => l10n.remPackSome(p, t),
        _ => l10n.remPackOther,
      },
      f.toPack != null ? CountdownTarget.packing : CountdownTarget.today,
    ),
    Countdown.dayBefore => (
      l10n.remFlyTitle,
      [
        if (f.weather case final w?) l10n.remFlyWeather(where, w.minC, w.maxC, w.words(l10n)),
        switch (f.documents) {
          null => l10n.remFlyCheckDocs,
          final n => l10n.remFlyDocs(n),
        },
      ].join(' '),
      CountdownTarget.documents,
    ),
    Countdown.tripDay => (l10n.remDayTitle, _dayOne(l10n, trip, f), CountdownTarget.today),
  };
  return Reminder(id: reminderId(trip.id, kind), tripId: trip.id, kind: kind, at: kind.at(trip.startDate), title: title, body: body, target: target);
}

String _dayOne(AppLocalizations l10n, Trip trip, CountdownFacts f) {
  final parts = <String>[];
  if (f.dayOne.isNotEmpty) {
    final (time, name) = f.dayOne.first;
    parts.add(l10n.remDayFirst(name, time));
  }
  final first = f.stays.where((s) => s.checkIn == trip.startDate).firstOrNull;
  if (first != null) {
    parts.add(switch (first.checkInTime) {
      final time? => l10n.remDayCheckInFrom(first.name, time),
      null => l10n.remDayCheckIn(first.name),
    });
  }
  if (f.dayOne.length > 1) {
    final (time, name) = f.dayOne.last;
    parts.add(l10n.remDayThen(name, time));
  }
  return parts.isEmpty ? l10n.remDayOther : parts.join(' ');
}
