// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appName => 'Tripalm';

  @override
  String get signInPitch =>
      'Alle Pläne, Orte und Ausgaben deiner Reise in der Hosentasche. Auch ohne Empfang.';

  @override
  String signInMissingConfig(String names) {
    return 'Fehlende Build-Einstellungen: $names';
  }

  @override
  String get signInApple => 'Weiter mit Apple';

  @override
  String get signInGoogle => 'Weiter mit Google';

  @override
  String get signInReviewer => 'Anmeldung für App-Store-Prüfer';

  @override
  String get signInEmail => 'E-Mail';

  @override
  String get signInPassword => 'Passwort';

  @override
  String get signInSubmit => 'Anmelden';

  @override
  String get signInInvitedOnly =>
      'Eine Reise sehen nur die, die dazu eingeladen sind';

  @override
  String signInFailed(String message) {
    return 'Anmeldung fehlgeschlagen: $message';
  }

  @override
  String get tripsComing => 'Demnächst';

  @override
  String get tripsPast => 'Vergangen';

  @override
  String get newTrip => 'Neue Reise';

  @override
  String get myAccount => 'Mein Konto';

  @override
  String get signOut => 'Abmelden';

  @override
  String get photoCredit => 'Foto';

  @override
  String get anotherPhoto => 'Anderes Foto';

  @override
  String get countdownNow => 'Gerade unterwegs';

  @override
  String countdownDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Noch $days Tage',
      one: 'Morgen geht’s los',
    );
    return '$_temp0';
  }

  @override
  String get noTripsTitle => 'Hier gibt es noch keine Reisen';

  @override
  String get noTripsBody =>
      'Du willst verreisen? Erstelle eine Reise und lade alle ein, die mitkommen. Alles bleibt für alle auf dem gleichen Stand.';

  @override
  String get waitingInviteTitle => 'Wartest du auf eine Einladung?';

  @override
  String get waitingInviteBody =>
      'Wenn jemand die E-Mail-Adresse einlädt, mit der du angemeldet bist, erscheint die Einladung hier. Zum Aktualisieren nach unten ziehen.';

  @override
  String get tabToday => 'Plan';

  @override
  String get tabPool => 'Orte';

  @override
  String get tabMap => 'Karte';

  @override
  String get tabMore => 'Mehr';

  @override
  String get addToPool => 'Zur Sammlung hinzufügen';

  @override
  String get addLink => 'Link von TikTok, Instagram oder zu einem Artikel';

  @override
  String get addPlace => 'Neuer Ort';

  @override
  String get offlineBanner =>
      'Du bist offline. Du siehst, was auf dem Handy gespeichert ist. Neue Ausgaben werden gespeichert, sobald du wieder online bist.';

  @override
  String get moreChecklist => 'Vor der Reise';

  @override
  String get moreImports => 'Importiert';

  @override
  String get moreStays => 'Unterkünfte';

  @override
  String get moreTimeline => 'Zeitleiste';

  @override
  String get moreExpenses => 'Ausgaben';

  @override
  String get moreDocuments => 'Dokumente';

  @override
  String get moreNotifications => 'Mitteilungen';

  @override
  String get moreSwitchTrip => 'Reise wechseln';

  @override
  String get settings => 'Einstellungen';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get settingsLanguageHint =>
      'Gilt für die App und die Website auf allen deinen Geräten.';

  @override
  String get settingsLanguageAuto => 'Wie mein Gerät';

  @override
  String get settingsSaveFailed =>
      'Noch nicht in deinem Konto gespeichert. Wir versuchen es erneut, sobald du online bist.';

  @override
  String get deleteTrip => 'Reise löschen';

  @override
  String get deleteTripHint => 'Du kannst sie 30 Tage lang wiederherstellen';

  @override
  String deleteTripTitle(String name) {
    return '$name löschen?';
  }

  @override
  String get deleteTripBody =>
      'Die Reise verschwindet für dich und alle Eingeladenen. Du kannst sie 30 Tage lang unter „Zuletzt gelöscht“ wiederherstellen. Danach wird sie samt Dokumenten und Videos endgültig gelöscht.';

  @override
  String get leaveTrip => 'Reise verlassen';

  @override
  String get leaveTripHint => 'Für alle anderen bleibt die Reise bestehen';

  @override
  String leaveTripTitle(String name) {
    return '$name verlassen?';
  }

  @override
  String get leaveTripBody =>
      'Für alle anderen bleibt die Reise, wie sie ist. Wenn du zurückkommen möchtest, muss dich jemand aus der Reise erneut einladen.';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get undo => 'Rückgängig';

  @override
  String tripDeleted(String name) {
    return '„$name“ wurde gelöscht';
  }

  @override
  String tripLeft(String name) {
    return 'Du hast „$name“ verlassen';
  }

  @override
  String get tripRemoveFailed =>
      'Das hat nicht geklappt. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get recentlyDeleted => 'Zuletzt gelöscht';

  @override
  String recentlyDeletedCount(int count) {
    return 'Zuletzt gelöscht ($count)';
  }

  @override
  String get recentlyDeletedIntro =>
      'Gelöschte Reisen bleiben 30 Tage hier. Beim Wiederherstellen kommt die Reise für alle zurück, die dabei waren, mit allem, was dazugehörte.';

  @override
  String get recentlyDeletedEmpty =>
      'Hier ist nichts. Gelöschte Reisen erscheinen hier 30 Tage lang.';

  @override
  String get recentlyDeletedCreatorOnly =>
      'Nur wer eine Reise erstellt hat, sieht sie hier und kann sie wiederherstellen.';

  @override
  String get restore => 'Wiederherstellen';

  @override
  String deletedAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Vor $days Tagen gelöscht',
      one: 'Gestern gelöscht',
      zero: 'Heute gelöscht',
    );
    return '$_temp0';
  }

  @override
  String daysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Noch $days Tage',
      one: 'Noch 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get tabHome => 'Reise';

  @override
  String get homeMorning => 'Guten Morgen!';

  @override
  String get homeEvening => 'Guten Abend';

  @override
  String get homeSetOff => 'Los geht’s!';

  @override
  String homeDayIn(String day, String city) {
    return '$day in $city';
  }

  @override
  String homeDayOf(int n, int total) {
    return 'Tag $n von $total';
  }

  @override
  String homeNowUntil(String time) {
    return 'Jetzt · bis $time';
  }

  @override
  String get homeNow => 'Jetzt';

  @override
  String homeNextAt(String time) {
    return 'Als Nächstes · $time';
  }

  @override
  String homeFirstAt(String time) {
    return 'Erster Stopp · $time';
  }

  @override
  String get homeNextAnytime => 'Als Nächstes auf der Liste';

  @override
  String get homeAnytime => 'Jederzeit';

  @override
  String homeMinutes(int n) {
    return '$n Min.';
  }

  @override
  String homeHours(String time) {
    return '$time Std.';
  }

  @override
  String homeLeft(String time) {
    return 'Noch $time';
  }

  @override
  String homeIn(String time) {
    return 'In $time';
  }

  @override
  String homeWalk(int n) {
    return 'Ca. $n Min. zu Fuß';
  }

  @override
  String homeRide(int n) {
    return 'Ca. $n Min. mit Bus und Bahn';
  }

  @override
  String get homeNavigate => 'Route';

  @override
  String homeNavigateTo(String place) {
    return 'Route zu $place';
  }

  @override
  String get homeDone => 'Hier fertig';

  @override
  String homeMarkedDone(String stop) {
    return '„$stop“ als erledigt markiert';
  }

  @override
  String get homeDetails => 'Details';

  @override
  String get homeLater => 'Später heute';

  @override
  String get homeFullPlan => 'Ganzer Plan';

  @override
  String homeMoreStops(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'und $n weitere Stopps',
      one: 'und 1 weiterer Stopp',
    );
    return '$_temp0';
  }

  @override
  String get homeDocsToday => 'Dokumente für heute';

  @override
  String get homeAllDocs => 'Alle Dokumente';

  @override
  String get homeSpentToday => 'Heute bezahlt';

  @override
  String get homeAddExpense => 'Neue Ausgabe';

  @override
  String homeAbout(String amount) {
    return 'Ca. $amount';
  }

  @override
  String get homeTonight => 'Heute Nacht';

  @override
  String get homeNoHotel => 'Keine Unterkunft';

  @override
  String get homeAddHotel => 'Hotel hinzufügen';

  @override
  String get homeBackToHotel => 'Zurück zum Hotel';

  @override
  String get homeCall => 'Anrufen';

  @override
  String get homeDayDone => 'Das war’s für heute';

  @override
  String get homeDayDoneHint => 'Alle Stopps von heute liegen hinter dir';

  @override
  String get homeFreeDay => 'Ein freier Tag';

  @override
  String homeFreeDayHint(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Orte warten in der Sammlung',
      one: '1 Ort wartet in der Sammlung',
      zero: 'Füge dem Plan ein paar Orte hinzu',
    );
    return '$_temp0';
  }

  @override
  String get homeOpenPool => 'Sammlung öffnen';

  @override
  String homeTomorrow(String day) {
    return 'Morgen, $day';
  }

  @override
  String get homeTomorrowFree => 'Morgen ist noch frei';

  @override
  String get homeBefore => 'Vor der Reise';

  @override
  String get homeMissing => 'Fehlt noch';

  @override
  String homeNoBed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Nächte ohne Unterkunft',
      one: '1 Nacht ohne Unterkunft',
    );
    return '$_temp0';
  }

  @override
  String homeEmptyDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Tage sind noch leer',
      one: '1 Tag ist noch leer',
    );
    return '$_temp0';
  }

  @override
  String get homeAdd => 'Hinzufügen';

  @override
  String get homePlan => 'Planen';

  @override
  String get homePlannedDays => 'Geplante Tage';

  @override
  String homeOf(int n, int total) {
    return '$n von $total';
  }

  @override
  String get homeToPlan => 'Plan öffnen';

  @override
  String get homeDocs => 'Dokumente';

  @override
  String homeDocsSaved(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n gespeichert',
      zero: 'Noch keine',
    );
    return '$_temp0';
  }

  @override
  String homeOffline(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n offline verfügbar',
      zero: 'Keine offline verfügbar',
    );
    return '$_temp0';
  }

  @override
  String get homeAfterTitle => 'Was für eine Reise!';

  @override
  String homeDaysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get homeStops => 'Stopps';

  @override
  String get homeDays => 'Tage';

  @override
  String get homeExpenses => 'Ausgaben';

  @override
  String get homeSettle => 'Abrechnen';

  @override
  String homeOwes(String from, String to) {
    return 'Zahlt: $from · Bekommt: $to';
  }

  @override
  String get homeEven => 'Alles ausgeglichen, niemand schuldet etwas';

  @override
  String get homeSpentTotal => 'Insgesamt ausgegeben';

  @override
  String get homeAllExpenses => 'Alle Ausgaben';

  @override
  String get homeMissed => 'Nicht geschafft';

  @override
  String homeMissedHint(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Orte bleiben für das nächste Mal in der Sammlung',
      one: '1 Ort bleibt für das nächste Mal in der Sammlung',
    );
    return '$_temp0';
  }

  @override
  String get homeWhereNext => 'Wohin als Nächstes?';

  @override
  String get homeStartList => 'Erstelle eine Liste für die Zeit vor der Reise';

  @override
  String get homeAllTasksDone => 'Alle Aufgaben sind erledigt';

  @override
  String get homeNextTask => 'Nächste Aufgabe';

  @override
  String homeDue(String date) {
    return 'Bis $date';
  }

  @override
  String get homeTaskDone => 'Erledigt';

  @override
  String get homeStart => 'Anfangen';

  @override
  String get homeWholeList => 'Ganze Liste';

  @override
  String get homeSaveFailed =>
      'Das wurde nicht gespeichert. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get noteFree => 'Freie Notiz';

  @override
  String get noteNew => 'Neue Notiz';

  @override
  String get noteEdit => 'Notiz bearbeiten';

  @override
  String get noteText => 'Was ist geplant?';

  @override
  String get noteHint => 'Zum Beispiel: Shoppen in der Innenstadt';

  @override
  String get noteDay => 'Welcher Tag?';

  @override
  String get noteWhen => 'Wann?';

  @override
  String get noteNoTime => 'Keine Uhrzeit';

  @override
  String get noteFrom => 'Von';

  @override
  String get noteTo => 'Bis (optional)';

  @override
  String get noteDetails => 'Details (optional)';

  @override
  String noteAdd(int day) {
    return 'Zu Tag $day hinzufügen';
  }

  @override
  String get noteSave => 'Speichern';

  @override
  String get noteSaving => 'Wird gespeichert…';

  @override
  String get noteDelete => 'Löschen';

  @override
  String get noteNeedsText => 'Schreib zuerst etwas.';

  @override
  String get noteBadEnd => 'Das Ende muss nach dem Beginn liegen.';

  @override
  String get noteFailed =>
      'Die Notiz wurde nicht gespeichert. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get noteDeleteFailed =>
      'Die Notiz wurde nicht gelöscht. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String noteDayChip(int day, String date) {
    return 'Tag $day · $date';
  }

  @override
  String get travelers => 'Reisende';

  @override
  String travelersOnTrip(int n) {
    return 'Dabei ($n)';
  }

  @override
  String get travelersInvited => 'Eingeladen';

  @override
  String get travelersFormer => 'Früher dabei';

  @override
  String travelerMe(String name) {
    return '$name (ich)';
  }

  @override
  String get travelerNoName => 'Ohne Namen';

  @override
  String get travelerOrganizer => 'Organisiert die Reise';

  @override
  String get travelerCompanion => 'Kann bearbeiten und einladen';

  @override
  String get travelerSince => 'Dabei seit';

  @override
  String get travelerPaid => 'Bezahlt';

  @override
  String get travelerTasks => 'Aufgaben';

  @override
  String get travelerRename => 'Namen für diese Reise ändern';

  @override
  String get travelerRenameTitle => 'Welcher Name soll angezeigt werden?';

  @override
  String get travelerSave => 'Speichern';

  @override
  String get travelerHandOver => 'Organisation übergeben';

  @override
  String travelerHandOverTitle(String name) {
    return 'Organisation an $name übergeben?';
  }

  @override
  String get travelerHandOverBody =>
      'Nur wer die Reise organisiert, kann Reisende entfernen und die Reise löschen. Du kannst dir die Rolle nicht selbst zurückholen.';

  @override
  String travelerHandedOver(String name) {
    return '$name organisiert jetzt die Reise';
  }

  @override
  String get travelerRemove => 'Aus der Reise entfernen';

  @override
  String travelerRemoveTitle(String name) {
    return '$name aus der Reise entfernen?';
  }

  @override
  String travelerRemoveAccess(String name) {
    return 'Die Reise verschwindet ohne Mitteilung vom Handy von $name.';
  }

  @override
  String get travelerRemoveKeeps =>
      'Hinzugefügte Orte, Dokumente und Ausgaben bleiben in der Reise.';

  @override
  String travelerRemoveTasks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n offene Aufgaben sind wieder für alle frei.',
      one: 'Eine offene Aufgabe ist wieder für alle frei.',
    );
    return '$_temp0';
  }

  @override
  String get travelerOpenBalance => 'Offener Betrag';

  @override
  String get travelerOpenBalanceHint =>
      'Bleibt nach dem Entfernen in der Ausgabenübersicht.';

  @override
  String travelerRemoved(String name) {
    return '$name ist nicht mehr dabei';
  }

  @override
  String get travelerBringBack => 'Zurückholen';

  @override
  String get travelerFormerHint => 'Die Ausgaben und Orte sind noch da';

  @override
  String get travelerOnlyOrganizer =>
      'Nur wer die Reise organisiert, kann Reisende entfernen.';

  @override
  String get travelerOrganizerLeaves =>
      'Um die Reise zu verlassen, übergib zuerst die Organisation an jemand anderen.';

  @override
  String get travelersAdd => 'Reisende hinzufügen';

  @override
  String get travelersAddMail => 'Per E-Mail einladen';

  @override
  String get travelersAddHint =>
      'Die E-Mail-Adresse, mit der sich die Person anmeldet. Die Einladung wartet dann in ihrer App auf eine Antwort.';

  @override
  String get travelersAddTell =>
      'Die App verschickt keine E-Mail. Sag also selbst Bescheid.';

  @override
  String get travelersInvite => 'Einladen';

  @override
  String get travelersBadMail => 'Das sieht nicht wie eine E-Mail-Adresse aus.';

  @override
  String get travelersAlready =>
      'Diese E-Mail-Adresse ist schon bei der Reise dabei.';

  @override
  String get travelersBlocked =>
      'Diese Person wurde aus der Reise entfernt. Nur wer die Reise organisiert, kann sie zurückholen.';

  @override
  String get travelersInviteSaved => 'Einladung gespeichert';

  @override
  String get travelersInviteCanceled => 'Einladung zurückgezogen';

  @override
  String get travelersFailed =>
      'Das wurde nicht gespeichert. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get nameNotAllowed =>
      'Dieser Name enthält ein beleidigendes Wort. Wähle einen anderen Namen.';

  @override
  String travelersSee(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Reisende, Liste öffnen',
      one: '1 Person, Liste öffnen',
    );
    return '$_temp0';
  }

  @override
  String get tripGone => 'Du hast keinen Zugriff mehr auf diese Reise';

  @override
  String homeLeaveAt(String time) {
    return 'Um $time losgehen';
  }

  @override
  String get homeLeaveNow => 'Zeit loszugehen';

  @override
  String homeWalkExact(int n) {
    return '$n Min. zu Fuß';
  }

  @override
  String homeDriveExact(int n) {
    return '$n Min. mit dem Auto';
  }

  @override
  String homeLines(int n, String lines) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Linien $lines',
      one: 'Linie $lines',
    );
    return '$_temp0';
  }

  @override
  String get wxClear => 'Klar';

  @override
  String get wxPartly => 'Teils bewölkt';

  @override
  String get wxCloudy => 'Bewölkt';

  @override
  String get wxFog => 'Nebel';

  @override
  String get wxRain => 'Regen';

  @override
  String get wxSnow => 'Schnee';

  @override
  String get wxStorm => 'Gewitter';

  @override
  String wxFrom(String sky, String time) {
    return '$sky ab $time';
  }

  @override
  String wxUntil(String sky, String time) {
    return '$sky bis $time';
  }

  @override
  String wxBetween(String sky, String from, String to) {
    return '$sky von $from bis $to';
  }

  @override
  String wxAtStop(String sky, int chance) {
    return '$sky während deines Besuchs, $chance % Wahrscheinlichkeit';
  }

  @override
  String wxDayNight(String max, String min) {
    return '$max am Tag, $min in der Nacht';
  }

  @override
  String get wxHours => 'Stunde für Stunde';

  @override
  String get wxTitle => 'Wetter';

  @override
  String get wxPlanned => 'Dein Plan';

  @override
  String wxSunset(String time) {
    return 'Sonnenuntergang $time';
  }

  @override
  String wxWind(int speed) {
    return 'Wind bis $speed km/h';
  }

  @override
  String wxUpdated(String time) {
    return 'Aktualisiert $time';
  }

  @override
  String get wxForecast => 'Die Vorhersage';

  @override
  String get wxTomorrow => 'Die Vorhersage kommt morgen';

  @override
  String wxArrives(String date) {
    return 'Die Vorhersage kommt am $date';
  }

  @override
  String wxOnwards(String day) {
    return 'Ab $day';
  }

  @override
  String get wxEstimate =>
      'Mehr als eine Woche im Voraus ist das eine Schätzung. Sie aktualisiert sich von selbst.';

  @override
  String get wxMorning => 'Am Morgen';

  @override
  String get wxNoon => 'Ab Mittag';

  @override
  String get wxNoHours =>
      'Für diesen Tag gibt es noch keine stündliche Vorhersage.';

  @override
  String wxMoreDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n weitere Tage im Plan',
      one: '1 weiterer Tag im Plan',
    );
    return '$_temp0';
  }

  @override
  String get homeLate => 'Verspätet';

  @override
  String get lateTitle => 'Spät dran? Verschieben wir den Tag';

  @override
  String lateHowLong(String stop) {
    return 'Wie viel länger bei „$stop“?';
  }

  @override
  String get lateHowMuch => 'Wie viel später wird es?';

  @override
  String get lateHour => '1 Stunde';

  @override
  String lateWas(String time) {
    return 'Vorher $time';
  }

  @override
  String get lateBooked => 'Hat ein Ticket oder Dokument, die Zeit bleibt';

  @override
  String get lateSame => 'Keine Änderung';

  @override
  String lateRoom(int n, String stop) {
    return 'Du hast $n Min. bei „$stop“.';
  }

  @override
  String lateLeave(String stop, String time) {
    return 'Geh gegen $time los zu „$stop“.';
  }

  @override
  String lateMissed(String stop) {
    return 'Du schaffst es nicht rechtzeitig zu „$stop“.';
  }

  @override
  String get lateMidnight =>
      'Damit geht der Tag über Mitternacht hinaus. Wähle weniger Zeit oder lass einen Stopp aus.';

  @override
  String get lateNoDocs =>
      'Wir konnten nicht prüfen, welche Stopps Tickets haben. Der Tag lässt sich gerade nicht verschieben.';

  @override
  String lateMove(String time) {
    return 'Um $time verschieben';
  }

  @override
  String lateStay(String time) {
    return '$time länger bleiben';
  }

  @override
  String lateSkip(String stop) {
    return '„$stop“ auslassen';
  }

  @override
  String lateMoved(String time) {
    return 'Der Tag wurde um $time verschoben';
  }

  @override
  String lateStayed(String time) {
    return 'Du bleibst $time länger';
  }

  @override
  String lateSkipped(String stop) {
    return '„$stop“ ausgelassen. Bleibt ohne Uhrzeit am selben Tag';
  }

  @override
  String get partMorning => 'Vormittag';

  @override
  String get partNoon => 'Nachmittag';

  @override
  String get partEvening => 'Abend';

  @override
  String get partMorningHours => 'bis 12:00';

  @override
  String get partNoonHours => '12:00 bis 17:00';

  @override
  String get partEveningHours => 'ab 17:00';

  @override
  String get partEmpty =>
      'Frei. Zieh einen Stopp hierher oder füge einen Ort hinzu';

  @override
  String get stopDrag => 'Zum Sortieren ziehen';

  @override
  String get stopDetails => 'Details zum Ort und Route';

  @override
  String get stopPart => 'Tageszeit';

  @override
  String get stopTime => 'Uhrzeit';

  @override
  String get stopNoTime => 'Keine Uhrzeit';

  @override
  String get stopSetTime => 'Uhrzeit festlegen';

  @override
  String get stopEarlier => '15 Minuten früher';

  @override
  String get stopLater => '15 Minuten später';

  @override
  String get stopLength => 'Wie lange';

  @override
  String get stopDay => 'Tag';

  @override
  String get stopRemove => 'Vom Tag entfernen';

  @override
  String get stopSave => 'Speichern';

  @override
  String get stopClose => 'Schließen';

  @override
  String stopSaved(String stop) {
    return '$stop wurde aktualisiert';
  }

  @override
  String stopMovedTo(String stop, String time) {
    return '$stop um $time';
  }

  @override
  String get stopOrdered => 'Die Reihenfolge wurde aktualisiert';

  @override
  String stopMovedDay(String stop, int day) {
    return '$stop auf Tag $day verschoben';
  }

  @override
  String stopRemoved(String stop) {
    return '$stop wurde vom Tag entfernt';
  }

  @override
  String stopRemovedInPool(String stop) {
    return '$stop wurde vom Tag entfernt und bleibt in der Sammlung';
  }

  @override
  String get mapSearchHint => 'Karte durchsuchen';

  @override
  String get mapClearSearch => 'Suche löschen';

  @override
  String get mapPickDay => 'Tag auswählen';

  @override
  String get mapWholePool => 'Ganze Sammlung';

  @override
  String mapDay(int day) {
    return 'Tag $day';
  }

  @override
  String mapDayDate(int day, String date) {
    return 'Tag $day · $date';
  }

  @override
  String mapShownCount(int shown, int total) {
    return '$shown von $total Orten';
  }

  @override
  String get mapShowAll => 'Zurücksetzen';

  @override
  String get mapNoneInCategories =>
      'Hier gibt es keine Orte in den gewählten Kategorien.';

  @override
  String get mapNoResults => 'Kein solcher Ort in dieser Reise.';

  @override
  String get mapNoLocation => 'Kein Standort';

  @override
  String addedBy(String name) {
    return 'Hinzugefügt von $name';
  }

  @override
  String get save => 'Speichern';

  @override
  String get saving => 'Wird gespeichert…';

  @override
  String get delete => 'Löschen';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get close => 'Schließen';

  @override
  String get copy => 'Kopieren';

  @override
  String get change => 'Ändern';

  @override
  String get back => 'Zurück';

  @override
  String get remove => 'Entfernen';

  @override
  String get clear => 'Leeren';

  @override
  String get search => 'Suchen';

  @override
  String get sending => 'Wird gesendet…';

  @override
  String get all => 'Alle';

  @override
  String get me => 'Ich';

  @override
  String get other => 'Sonstiges';

  @override
  String get tryAgain => 'Erneut versuchen';

  @override
  String get loadFailed => 'Das konnte nicht geladen werden';

  @override
  String get saveFailed =>
      'Speichern fehlgeschlagen. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String listAnd(String items, String last) {
    return '$items und $last';
  }

  @override
  String quoted(String text) {
    return '„$text“';
  }

  @override
  String dayInTrip(int day) {
    return 'Tag $day';
  }

  @override
  String weekdayShort(String day) {
    return '$day';
  }

  @override
  String dateRange(String from, String to) {
    return '$from bis $to';
  }

  @override
  String get today => 'Heute';

  @override
  String get notesLabel => 'Notizen';

  @override
  String get notesOptional => 'Notizen (optional)';

  @override
  String get notALink => 'Das sieht nicht wie ein Link aus.';

  @override
  String get noLocation => 'Kein Standort';

  @override
  String get openInMaps => 'In Google Maps öffnen';

  @override
  String get nights => 'Nächte';

  @override
  String nightsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Nächte',
      one: '1 Nacht',
    );
    return '$_temp0';
  }

  @override
  String daysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get catFood => 'Essen';

  @override
  String get catBaths => 'Thermen';

  @override
  String get catSight => 'Sehenswertes';

  @override
  String get catMarket => 'Märkte';

  @override
  String get catShopping => 'Shopping';

  @override
  String get catNightlife => 'Bars';

  @override
  String get modeWalk => 'Zu Fuß';

  @override
  String get modeTransit => 'Bus und Bahn';

  @override
  String get modeCar => 'Auto';

  @override
  String get expAttractions => 'Sehenswertes';

  @override
  String get expTransport => 'Transport';

  @override
  String get expShopping => 'Shopping';

  @override
  String get expLodging => 'Unterkunft';

  @override
  String get docFlights => 'Flüge';

  @override
  String get docFlight => 'Flug';

  @override
  String get docLodging => 'Unterkunft';

  @override
  String get docTickets => 'Tickets';

  @override
  String get docTicket => 'Ticket';

  @override
  String get docInsurance => 'Versicherung';

  @override
  String get docPassports => 'Reisepässe';

  @override
  String get docPassport => 'Reisepass';

  @override
  String get docOne => 'Dokument';

  @override
  String get payPaid => 'Bezahlt';

  @override
  String get payAtProperty => 'Zahlung vor Ort';

  @override
  String get stayDirect => 'Direkt';

  @override
  String get srcTiktok => 'TikTok';

  @override
  String get srcInstagram => 'Instagram';

  @override
  String get srcArticle => 'Artikel';

  @override
  String get srcText => 'Text';

  @override
  String get srcVideo => 'Video';

  @override
  String get srcLink => 'Link';

  @override
  String get importQueued => 'Wartet';

  @override
  String get importReadingArticle => 'Wird gelesen';

  @override
  String get importDownloading => 'Video wird gelesen';

  @override
  String get importListening => 'Hört zu';

  @override
  String get importFinding => 'Orte werden gesucht';

  @override
  String get importReady => 'Fertig';

  @override
  String get importFailed => 'Fehlgeschlagen';

  @override
  String get kindFlight => 'Flug';

  @override
  String get kindLodging => 'Unterkunft';

  @override
  String get kindTransport => 'Fahrt';

  @override
  String get kindNote => 'Notiz';

  @override
  String get errSignIn => 'Du musst dich neu anmelden.';

  @override
  String get errOffline =>
      'Keine Verbindung. Prüfe dein Internet und versuche es noch einmal.';

  @override
  String errServer(int code) {
    return 'Etwas ist schiefgelaufen ($code). Versuche es noch einmal.';
  }

  @override
  String get errBusy => 'Zu viele Anfragen. Versuche es gleich noch einmal.';

  @override
  String get searchLimitPerson =>
      'Du hast dein Suchlimit vorerst erreicht. Füge einen Google-Maps-Link ein, markiere den Ort auf der Karte oder versuche es morgen wieder.';

  @override
  String get searchLimitApp =>
      'Die Suchen der App für diesen Monat sind aufgebraucht. Füge einen Google-Maps-Link ein oder markiere den Ort auf der Karte.';

  @override
  String get errMapsLink =>
      'In diesem Link haben wir keinen Standort gefunden.';

  @override
  String get errDocOffline =>
      'Dieses Dokument ist nicht auf dem Handy gespeichert, und es gibt keine Verbindung.';

  @override
  String get errDocNoApp =>
      'Keine App auf diesem Handy kann diese Datei öffnen.';

  @override
  String get errDocTooBig => 'Die Datei ist größer als 20 MB.';

  @override
  String get errStayNoRate =>
      'Das Hotel wurde gespeichert, aber es gibt keinen Wechselkurs. Die Ausgabe wurde deshalb nicht hinzugefügt.';

  @override
  String get errRateRetry =>
      'Kein Wechselkurs für diese Währung. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get errRate => 'Kein Wechselkurs für diese Währung.';

  @override
  String get errTripGone => 'Diese Reise ist nicht mehr verfügbar';

  @override
  String get poolTitle => 'Unsere Orte';

  @override
  String get poolSearch => 'Sammlung durchsuchen';

  @override
  String poolAll(int n) {
    return 'Alle $n';
  }

  @override
  String get poolPutOnDay => 'Einem Tag zuordnen';

  @override
  String get poolFindLocation => 'Standort suchen';

  @override
  String get poolDelete => 'Aus der Sammlung löschen';

  @override
  String poolMissing(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Orte haben keinen Standort',
      one: '1 Ort hat keinen Standort',
    );
    return '$_temp0';
  }

  @override
  String get poolFindNow => 'Jetzt suchen';

  @override
  String get poolHintTitle => 'Ein gutes Video gesehen?';

  @override
  String get poolHintBody =>
      'Füge einen Link von TikTok, Instagram oder zu einem Artikel ein, und wir finden die Orte darin';

  @override
  String get poolFromVideo => 'Aus einem Video';

  @override
  String get poolFromArticle => 'Aus einem Artikel';

  @override
  String importTextShort(int n) {
    return 'Der Text braucht mindestens $n Zeichen.';
  }

  @override
  String get importTextTitle => 'Text einfügen';

  @override
  String get importLinkTitle => 'Aus einem Link importieren';

  @override
  String get importTextIntro =>
      'Ein Artikel hinter einer Bezahlschranke oder eine Nachricht mit Tipps? Füge den Text ein, und wir finden die Orte darin.';

  @override
  String get importLinkIntro =>
      'Ein Video von TikTok oder Instagram oder ein Artikel mit Tipps. Wir finden die Orte und schlagen sie für die Sammlung vor.';

  @override
  String get importTextHint => 'Text hier einfügen';

  @override
  String get importPaste => 'Einfügen';

  @override
  String get importHaveLink => 'Ich habe einen Link';

  @override
  String get importNoLink => 'Kein Link? Text einfügen';

  @override
  String get importFind => 'Orte finden';

  @override
  String get importNewLink => 'Neuer Link';

  @override
  String importLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Noch $n kostenlose Importe',
      one: 'Noch 1 kostenloser Import',
    );
    return '$_temp0';
  }

  @override
  String get importLimitTrip =>
      'Die kostenlosen Importe dieser Reise sind aufgebraucht. Die gefundenen Orte bleiben, und du kannst weiter Orte von Hand hinzufügen.';

  @override
  String get importLimitPerson =>
      'Deine kostenlosen Importe für dieses Jahr sind aufgebraucht. Die gefundenen Orte bleiben, und du kannst weiter Orte von Hand hinzufügen.';

  @override
  String get importLimitApp =>
      'Die Importe der App für diesen Monat sind aufgebraucht. Am 1. geht es weiter, und du kannst weiter Orte von Hand hinzufügen.';

  @override
  String get importCaptionOnly =>
      'Diese Orte stammen aus der Bildunterschrift, nicht aus dem Video selbst.';

  @override
  String get aiAskTitle => 'An KI senden?';

  @override
  String get aiAskIntro =>
      'So finden wir die Orte. Sende keine Inhalte mit privaten Angaben.';

  @override
  String get aiAskWhat => 'Was gesendet wird';

  @override
  String get aiAskWhatBody =>
      'Das Video mit Bildunterschrift, oder der Artikel oder eingefügte Text, und dein Reiseziel';

  @override
  String get aiAskWho => 'Wer es bekommt';

  @override
  String get aiAskWhoBody => 'OpenRouter und Google, externe KI-Dienste';

  @override
  String get aiAskNot => 'Was nicht gesendet wird';

  @override
  String get aiAskNotBody =>
      'Dein Name, deine E-Mail-Adresse und deine Dokumente';

  @override
  String get aiAskAllowAndFind => 'Erlauben und Orte finden';

  @override
  String get aiAskAllow => 'Erlauben';

  @override
  String get aiAskNotNow => 'Nicht jetzt';

  @override
  String get aiAskOnce =>
      'Wir fragen nur einmal. Du kannst das in den Einstellungen ändern.';

  @override
  String get aiDeclinedTitle => 'Es wurde nichts gesendet.';

  @override
  String get aiDeclinedBody =>
      'Ohne Erlaubnis können wir in einem Import nicht nach Orten suchen, aber du kannst jederzeit einen Ort von Hand hinzufügen.';

  @override
  String get aiPermissionNeeded =>
      'Für Importe brauchen wir deine Erlaubnis, sie an KI zu senden.';

  @override
  String get aiPermissionFailed =>
      'Deine Antwort wurde nicht gespeichert. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get settingsAiImport => 'KI-Importe';

  @override
  String get settingsAiImportHint =>
      'Importe werden an OpenRouter und Google gesendet';

  @override
  String get placeAbout => 'Über den Ort';

  @override
  String get placeAboutByAi => 'Von KI geschrieben, kann Fehler enthalten';

  @override
  String get placeAboutOffer => 'Beschreibungen der Orte schreiben';

  @override
  String get aiPlacesTitle => 'Orte mit KI beschreiben?';

  @override
  String get aiPlacesIntro =>
      'Ein paar Worte zu jedem Ort in der Sammlung, auch zu später hinzugefügten.';

  @override
  String get aiPlacesWhatBody =>
      'Namen, Art und Adressen der Orte in deinen Reisen, die Reiseziele und was deine Importe über die Orte gesagt haben';

  @override
  String get aiPlacesAllow => 'Erlauben und beschreiben';

  @override
  String get settingsAiPlaces => 'KI-Beschreibungen von Orten';

  @override
  String get settingsAiPlacesHint =>
      'Angaben zu den Orten der Sammlung werden an OpenRouter und Google gesendet';

  @override
  String get settingsShareUsage => 'Nutzung und Abstürze teilen';

  @override
  String get settingsShareUsageHint =>
      'Welche Seiten geöffnet wurden und was abgestürzt ist, nie der Inhalt deiner Reisen';

  @override
  String get importByHand => 'Ort von Hand hinzufügen';

  @override
  String get importEmpty =>
      'Noch nichts importiert.\nFüge einen Link zu einem Video oder Artikel ein, und wir finden die Orte darin.';

  @override
  String importAdded(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Orte zur Sammlung hinzugefügt',
      one: '1 Ort zur Sammlung hinzugefügt',
    );
    return '$_temp0';
  }

  @override
  String importUpdated(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Orte aktualisiert',
      one: '1 Ort aktualisiert',
    );
    return '$_temp0';
  }

  @override
  String importUpdatedAndAdded(String updated, int n) {
    return '$updated, $n hinzugefügt';
  }

  @override
  String importSaveAdd(int n) {
    return 'Zur Sammlung hinzufügen ($n)';
  }

  @override
  String importSaveUpdate(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Orte aktualisieren',
      one: '1 Ort aktualisieren',
    );
    return '$_temp0';
  }

  @override
  String importSaveBoth(String update, int n) {
    return '$update und $n hinzufügen';
  }

  @override
  String get importNoneFound => 'In diesem Link haben wir keine Orte gefunden.';

  @override
  String importFound(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Wir haben $n Orte gefunden',
      one: 'Wir haben 1 Ort gefunden',
    );
    return '$_temp0';
  }

  @override
  String get importKnown => 'Schon in deiner Sammlung';

  @override
  String importKnownHint(int n) {
    return '$n · wir ergänzen diese Quelle';
  }

  @override
  String get importFresh => 'Neue Orte';

  @override
  String get importDone => 'Schon hinzugefügt';

  @override
  String get importWait =>
      'Das dauert etwa eine Minute. Du kannst das hier schließen, wir machen weiter. Du findest es unter „Mehr“ > „Importiert“.';

  @override
  String get importUnreadable => 'Wir konnten den Link nicht lesen';

  @override
  String get importUnreadableHint =>
      'Vielleicht ist der Inhalt privat, kostenpflichtig oder nicht verfügbar. Versuche es noch einmal oder kopiere den Text und füge ihn als neuen Import ein.';

  @override
  String get importRetrying => 'Neuer Versuch…';

  @override
  String get importInPool => 'In der Sammlung';

  @override
  String get importHaveIt => 'Haben wir das schon?';

  @override
  String get importJoins => 'Kommt zu ';

  @override
  String get joinTitle => 'Welcher Ort ist das?';

  @override
  String joinMeters(int n) {
    return '$n m vom gefundenen Ort entfernt';
  }

  @override
  String joinKm(String n) {
    return '$n km vom gefundenen Ort entfernt';
  }

  @override
  String get joinNoneNear =>
      'Kein Ort in der Nähe in der Sammlung. Du kannst nach dem Namen suchen.';

  @override
  String get joinNoResults => 'Nicht in der Sammlung gefunden.';

  @override
  String get joinSearch => 'Anderer Ort aus der Sammlung';

  @override
  String get joinNone => 'Keiner davon';

  @override
  String get joinAsNew => 'Als neuen Ort hinzufügen';

  @override
  String joinTo(String name) {
    return 'Mit $name zusammenführen';
  }

  @override
  String placeDeleteTitle(String name) {
    return '$name löschen?';
  }

  @override
  String placeDeleteBody(String days) {
    return 'Dieser Ort ist eingeplant: $days. Beim Löschen verschwindet er auch aus dem Plan.';
  }

  @override
  String placeDeleted(String name) {
    return '$name wurde aus der Sammlung gelöscht';
  }

  @override
  String placeDeletedBoth(String name) {
    return '$name wurde aus der Sammlung und dem Plan gelöscht';
  }

  @override
  String placeDeleteFailed(String name) {
    return '$name konnte nicht gelöscht werden. Prüfe deine Verbindung und versuche es noch einmal.';
  }

  @override
  String get placeWhichDay => 'Welcher Tag?';

  @override
  String placeAddedTo(String name, String day) {
    return '$name hinzugefügt: $day';
  }

  @override
  String get placeNeedsName => 'Der Ort braucht einen Namen.';

  @override
  String get placeEdit => 'Ort bearbeiten';

  @override
  String get placeName => 'Name des Ortes';

  @override
  String get placeNameOrLink => 'Name des Ortes oder Google-Maps-Link';

  @override
  String get placeNotInPool => 'Dieser Ort ist nicht mehr in der Sammlung.';

  @override
  String placeOnDay(String day) {
    return 'Geplant: $day';
  }

  @override
  String get placeSearchMaps => 'In Google Maps suchen';

  @override
  String get placeFixLocation => 'Standort korrigieren';

  @override
  String get placeAddressCopied => 'Adresse kopiert';

  @override
  String get placeShowOnMap => 'Auf der Karte zeigen';

  @override
  String get placeNoLocationYet =>
      'Noch kein Standort, deshalb ist dieser Ort nicht auf der Karte.';

  @override
  String get placeHeard => 'Woher wir den Ort kennen';

  @override
  String placeSources(int n) {
    return '$n Quellen';
  }

  @override
  String placeSameSource(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n weitere Orte aus dieser Quelle',
      one: '1 weiterer Ort aus dieser Quelle',
    );
    return '$_temp0';
  }

  @override
  String get srcWatchTiktok => 'Auf TikTok ansehen';

  @override
  String get srcWatchInstagram => 'Auf Instagram ansehen';

  @override
  String get srcReadArticle => 'Artikel lesen';

  @override
  String get srcPastedText => 'Eingefügter Text';

  @override
  String get srcUploadedVideo => 'Hochgeladenes Video';

  @override
  String get srcOpenLink => 'Link öffnen';

  @override
  String locateTitle(String name) {
    return 'Wo ist $name?';
  }

  @override
  String get locateNone =>
      'Nichts gefunden. Versuche einen anderen Namen oder einen Google-Maps-Link, oder markiere den Ort auf der Karte.';

  @override
  String get locateSave => 'Standort speichern';

  @override
  String get locateMark => 'Selbst auf der Karte markieren';

  @override
  String get locatePartFailed =>
      'Einige wurden nicht gespeichert. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String locateLooking(int done, int total) {
    return 'Standorte werden gesucht… $done/$total';
  }

  @override
  String locateFound(int n, int total) {
    return 'Standorte für $n von $total gefunden';
  }

  @override
  String get locateCheck =>
      'Prüfe, ob das die richtigen Orte sind. Du kannst einen abwählen oder selbst suchen.';

  @override
  String get locateNothing => 'Nichts zu speichern';

  @override
  String locateSaveCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Standorte speichern',
      one: '1 Standort speichern',
    );
    return '$_temp0';
  }

  @override
  String get locateSaved => 'Gespeichert';

  @override
  String get locateSearching => 'Suche…';

  @override
  String get locateNotFound => 'Nicht gefunden';

  @override
  String get locateManual => 'Selbst suchen';

  @override
  String get locateDrag => 'Bewege die Karte, bis die Nadel auf dem Ort liegt';

  @override
  String get locateHere => 'Hier ist es';

  @override
  String placeUpdated(String name) {
    return '$name wurde aktualisiert';
  }

  @override
  String get placeCategory => 'Kategorie';

  @override
  String get placePlanDay => 'Einem Tag zuordnen?';

  @override
  String get placePoolOnly => 'Nur Sammlung';

  @override
  String get placeNoDay => 'Kein Tag';

  @override
  String get placeWhatToAdd => 'Was möchtest du ergänzen?';

  @override
  String get placeLinkHint => 'Link zu einem Artikel, Reel oder TikTok';

  @override
  String get placeUpdateExisting => 'Bestehenden Ort aktualisieren';

  @override
  String get placeIsOther => 'Das ist ein anderer Ort, neu hinzufügen';

  @override
  String get placeAddToDay => 'Zum Tag hinzufügen';

  @override
  String get placeAlready => 'Dieser Ort ist schon in der Sammlung';

  @override
  String get placeLocated =>
      'Standort gefunden, der Ort erscheint auf der Karte';

  @override
  String get placeNoResults =>
      'Nichts gefunden. Du kannst ohne Standort speichern oder einen Google-Maps-Link einfügen.';

  @override
  String dayAdded(int n, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Orte hinzugefügt: $day',
      one: '1 Ort hinzugefügt: $day',
    );
    return '$_temp0';
  }

  @override
  String get dayUndoFailed =>
      'Rückgängig machen fehlgeschlagen. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String dayAddTo(String day) {
    return 'Hinzufügen: $day';
  }

  @override
  String dayFrom(String time) {
    return 'Ab $time';
  }

  @override
  String get dayAtEnd => 'Am Ende des Tages';

  @override
  String get dayFromPool => 'Aus der Sammlung';

  @override
  String get dayPoolEmpty =>
      'Die Sammlung ist noch leer. Du kannst einen neuen Ort hinzufügen.';

  @override
  String get dayNoSuchPlace => 'Kein solcher Ort in der Sammlung.';

  @override
  String dayAlreadyOn(String days) {
    return 'Schon eingeplant: $days';
  }

  @override
  String dayPick(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Orte hinzufügen',
      one: '1 Ort hinzufügen',
      zero: 'Wähle Orte zum Hinzufügen',
    );
    return '$_temp0';
  }

  @override
  String todayTitleIn(int day, String city) {
    return 'Tag $day in $city';
  }

  @override
  String todayIn(int n) {
    return 'In $n Min.';
  }

  @override
  String todayInHours(int h, int n) {
    return 'In $h Std. $n Min.';
  }

  @override
  String get todayNext => 'Als Nächstes';

  @override
  String get durHour => '1 Stunde';

  @override
  String get durHourHalf => '1,5 Stunden';

  @override
  String get durTwoHours => '2 Stunden';

  @override
  String durMinutes(int n) {
    return '$n Min.';
  }

  @override
  String durHours(String n) {
    return '$n Stunden';
  }

  @override
  String get todayDone => 'Erledigt';

  @override
  String todayFree(String from, String to) {
    return 'Frei von $from bis $to';
  }

  @override
  String get todayAddHere => 'Hier hinzufügen';

  @override
  String get todayEmpty =>
      'Dieser Tag ist noch leer. Füge Orte aus der Sammlung hinzu.';

  @override
  String get mapDayEmpty =>
      'An diesem Tag gibt es keine Orte mit Standort. Füge Orte aus der Sammlung oder über das Plus hinzu.';

  @override
  String get mapPoolEmpty =>
      'In der Sammlung gibt es noch keine Orte mit Standort.';

  @override
  String get yourTrips => 'Deine Reisen';

  @override
  String get tripsLoadFailed => 'Deine Reisen konnten nicht geladen werden.';

  @override
  String get allTrips => 'Alle Reisen';

  @override
  String get tripOpenNow => 'Gerade geöffnet';

  @override
  String get secDocuments => 'Dokumente';

  @override
  String get secBookings => 'Buchungen';

  @override
  String get secMoney => 'Geld und Handy';

  @override
  String get secHome => 'Zu Hause';

  @override
  String get secEssentials => 'Das Wichtigste';

  @override
  String get secClothes => 'Kleidung';

  @override
  String get secHealth => 'Kosmetik und Gesundheit';

  @override
  String get secGear => 'Ausrüstung';

  @override
  String get dueOnDay => 'Am Tag des Flugs';

  @override
  String dueDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Tage vorher',
      one: '1 Tag vorher',
    );
    return '$_temp0';
  }

  @override
  String get dueWeek => '1 Woche vorher';

  @override
  String get dueTwoWeeks => '2 Wochen vorher';

  @override
  String get dueMonth => '1 Monat vorher';

  @override
  String get dueTwoMonths => '2 Monate vorher';

  @override
  String get ideaPassportValid => 'Reisepass noch mindestens 6 Monate gültig';

  @override
  String get ideaInsurance => 'Reiseversicherung';

  @override
  String get ideaCheckIn => 'Für den Flug einchecken';

  @override
  String get ideaFlights => 'Hin- und Rückflug';

  @override
  String get ideaHotel => 'Ein Hotel für jede Nacht';

  @override
  String get ideaTransfer => 'Transfer vom Flughafen';

  @override
  String ideaCash(String currency) {
    return 'Bargeld bestellen ($currency)';
  }

  @override
  String get ideaCard => 'Prüfen, ob die Kreditkarte im Ausland funktioniert';

  @override
  String get ideaEsim => 'eSIM oder Roaming-Paket';

  @override
  String get ideaMaps => 'Offline-Karten herunterladen';

  @override
  String ideaMapsOf(String place) {
    return 'Offline-Karten herunterladen: $place';
  }

  @override
  String get ideaPlants => 'Jemand, der die Pflanzen gießt';

  @override
  String get ideaFridge => 'Kühlschrank leeren und Boiler ausschalten';

  @override
  String get ideaPassport => 'Reisepass';

  @override
  String get ideaWallet => 'Geldbeutel und Kreditkarte';

  @override
  String get ideaCharger => 'Ladegerät und Powerbank';

  @override
  String ideaAdapter(String plugs) {
    return 'Reiseadapter für Steckdosen Typ $plugs';
  }

  @override
  String get ideaPlugOr => ' oder ';

  @override
  String get ideaShoes => 'Bequeme Laufschuhe';

  @override
  String get ideaCoat => 'Warmer Mantel';

  @override
  String get ideaGloves => 'Handschuhe und Mütze';

  @override
  String get ideaSunHat => 'Sonnenhut und Sonnenbrille';

  @override
  String get ideaSwimsuit => 'Badesachen und Badelatschen für die Thermen';

  @override
  String get ideaMedicine => 'Regelmäßige Medikamente';

  @override
  String get ideaToiletries => 'Kulturbeutel';

  @override
  String get ideaHeadphones => 'Kopfhörer';

  @override
  String get ideaLiquids =>
      'Durchsichtiger Beutel für Flüssigkeiten im Flugzeug';

  @override
  String get checkWhatPack => 'Was musst du einpacken?';

  @override
  String get checkWhatDo => 'Was muss erledigt werden?';

  @override
  String get checkNotSaved =>
      'Nicht gespeichert. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get checkNewItem => 'Neuer Gegenstand zum Einpacken';

  @override
  String get checkEditItem => 'Gegenstand bearbeiten';

  @override
  String get checkNewTask => 'Neue Aufgabe';

  @override
  String get checkEditTask => 'Aufgabe bearbeiten';

  @override
  String get checkPackHint => 'Was kommt mit?';

  @override
  String get checkTaskHint => 'Was ist zu tun?';

  @override
  String get checkGroup => 'Gruppe';

  @override
  String get checkTopic => 'Thema';

  @override
  String get checkByWhen => 'Bis wann';

  @override
  String get checkNoDate => 'Kein Termin';

  @override
  String get checkWho => 'Wer';

  @override
  String get checkAnyone => 'Egal wer';

  @override
  String get checkEachPerson => 'Jede Person';

  @override
  String get checkNote => 'Notiz (optional)';

  @override
  String get checkAdd => 'Zur Liste hinzufügen';

  @override
  String get checkNotDeleted =>
      'Nicht gelöscht. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get checkDelete => 'Von der Liste löschen';

  @override
  String get checkNotAdded =>
      'Nicht hinzugefügt. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get checkIdeasTitle => 'Ideen für die Liste';

  @override
  String checkIdeasHint(String place) {
    return 'Passend zu $place und deinen Reisedaten. Wähle ab, was du nicht brauchst.';
  }

  @override
  String get checkIdeasNone => 'Alle Ideen stehen schon auf der Liste.';

  @override
  String get checkTasks => 'Aufgaben';

  @override
  String get checkPacking => 'Packen';

  @override
  String checkAddCount(int n) {
    return '$n zur Liste hinzufügen';
  }

  @override
  String get checkSomeone => 'Jemand aus der Reise';

  @override
  String checkDaysLeft(int n) {
    return 'Noch $n Tage';
  }

  @override
  String get checkFlyTomorrow => 'Morgen geht der Flug';

  @override
  String get checkFlyToday => 'Heute geht der Flug';

  @override
  String get checkStarted => 'Die Reise hat begonnen';

  @override
  String get checkTickFailed =>
      'Das Häkchen wurde nicht gespeichert. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get checkTitle => 'Vor der Reise';

  @override
  String get checkIdeas => 'Ideen';

  @override
  String get checkItem => 'Gegenstand';

  @override
  String get checkTask => 'Aufgabe';

  @override
  String checkProgress(int done, int total, int packed, int toPack) {
    return 'Aufgaben $done/$total · Mein Gepäck $packed/$toPack';
  }

  @override
  String checkTasksOf(int done, int total) {
    return 'Aufgaben $done/$total';
  }

  @override
  String get checkNoTasks =>
      'Noch keine Aufgaben. Du kannst mit einer fertigen Liste für dein Reiseziel und deine Daten anfangen und löschen, was du nicht brauchst.';

  @override
  String get checkMine => 'Meine';

  @override
  String get checkOpen => 'Offen';

  @override
  String get checkEveryone => 'Alle';

  @override
  String get checkAllDone => 'Alles erledigt, bereit zum Abflug!';

  @override
  String checkLate(String date) {
    return 'Überfällig · war fällig am $date';
  }

  @override
  String checkDue(String date, String when) {
    return 'Bis $date · $when';
  }

  @override
  String get checkAuto =>
      'Automatisch abgehakt: Unter „Unterkünfte“ gibt es ein Hotel';

  @override
  String checkEachOf(int n, int total) {
    return 'Jede Person · $n von $total';
  }

  @override
  String checkDoneBy(String name) {
    return 'Erledigt · $name';
  }

  @override
  String get checkNoPacking =>
      'Die Packliste ist leer. Alle haken ab, was sie selbst eingepackt haben, also reicht eine Liste für alle.';

  @override
  String checkPackedOf(int n, int total) {
    return 'Eingepackt $n/$total';
  }

  @override
  String get checkOwnOnly =>
      'Alle haken nur ab, was sie selbst eingepackt haben';

  @override
  String get checkLongPress =>
      'Halte einen Eintrag gedrückt, um ihn zu bearbeiten oder zu löschen';

  @override
  String get checkReady => 'bereit';

  @override
  String get checkReadyList => 'Fertige Liste';

  @override
  String get checkAddOwn => 'Eigene hinzufügen';

  @override
  String get shareTitle => 'Mit einer Reise teilen';

  @override
  String get shareNoTrips =>
      'Noch keine Reisen. Erstelle eine Reise und versuche es noch einmal.';

  @override
  String get shareWhichTrip => 'Welche Reise';

  @override
  String get shareNoLink =>
      'Wir haben darin keinen Link gefunden. Teile einen Link zu einem Video oder Artikel.';

  @override
  String get shareWillFind => 'Wir finden die Orte darin';

  @override
  String get newSearchFailed =>
      'Die Suche hat nicht geklappt. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String newNameTo(String places) {
    return 'Reise nach $places';
  }

  @override
  String get newMoney => 'Währungen';

  @override
  String get newLocalMoney => 'Währung vor Ort';

  @override
  String get newHomeMoney => 'Heimatwährung';

  @override
  String newInviteFailed(String names) {
    return 'Die Reise wurde erstellt, aber wir konnten nicht einladen: $names. Du kannst es in der Reise noch einmal versuchen.';
  }

  @override
  String get newFailed =>
      'Die Reise konnte nicht erstellt werden. Versuche es noch einmal.';

  @override
  String newStep(int n) {
    return '$n von 3';
  }

  @override
  String get newWhere => 'Wohin geht die Reise?';

  @override
  String newRemove(String name) {
    return '$name entfernen';
  }

  @override
  String get newCityHint => 'Eine Stadt, zum Beispiel Rom';

  @override
  String get newMoreCity => 'Weitere Stadt…';

  @override
  String get newName => 'Name der Reise';

  @override
  String get newSuggestion => 'Vorschlag';

  @override
  String get newPickMoney =>
      'Womit bezahlt man dort? Wähle eine Währung vor Ort.';

  @override
  String newMoneyLine(String local, String home) {
    return 'Vor Ort $local · Zu Hause $home';
  }

  @override
  String get newNextWhen => 'Weiter: Wann?';

  @override
  String get newPickDay => 'Tag auswählen';

  @override
  String get newWhen => 'Wann?';

  @override
  String get newLeave => 'Hinreise';

  @override
  String get newReturn => 'Rückreise';

  @override
  String newLength(String days, String nights) {
    return '$days, $nights';
  }

  @override
  String get newNextWho => 'Weiter: Wer kommt mit?';

  @override
  String get newWho => 'Wer kommt mit?';

  @override
  String get newWhoHint =>
      'Gib die E-Mail-Adresse ein, mit der sich die Person anmeldet. Die Reise erscheint dann von selbst bei ihr.';

  @override
  String newBadMail(String mail) {
    return '„$mail“ sieht nicht wie eine E-Mail-Adresse aus.';
  }

  @override
  String get newSkip => 'Du kannst das auch überspringen und später einladen.';

  @override
  String get newPreview => 'So wird es aussehen';

  @override
  String newWith(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'mit $n weiteren Personen',
      one: 'mit 1 weiteren Person',
    );
    return '$_temp0';
  }

  @override
  String get newCreating => 'Wird erstellt…';

  @override
  String get newGo => 'Los geht’s';

  @override
  String get newPrevMonth => 'Voriger Monat';

  @override
  String get newNextMonth => 'Nächster Monat';

  @override
  String get stayDates => 'Check-in und Check-out';

  @override
  String get stayNeedsName => 'Das Hotel braucht einen Namen.';

  @override
  String get stayBadPrice => 'Der Preis sieht nicht wie eine Zahl aus.';

  @override
  String get staySaveFailed =>
      'Das Hotel wurde nicht gespeichert. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get stayNew => 'Neues Hotel';

  @override
  String get stayEdit => 'Hotel bearbeiten';

  @override
  String get stayName => 'Hotelname oder Google-Maps-Link';

  @override
  String get stayFind => 'Standort suchen';

  @override
  String get stayAddress => 'Adresse (wie in der Buchung)';

  @override
  String get stayCity => 'Stadt';

  @override
  String get stayDatesLabel => 'Daten';

  @override
  String get stayConfirmation => 'Bestätigungsnummer';

  @override
  String get stayProvider => 'Gebucht über (Booking, Airbnb…)';

  @override
  String get stayTotal => 'Gesamtpreis';

  @override
  String get optional => 'Optional';

  @override
  String get stayPaidHint =>
      'Ein bezahltes Hotel mit Preis wird auch zu den Ausgaben hinzugefügt.';

  @override
  String get stayMore => 'Mehr Details: Zeiten, Telefon, Stornierung, Notizen';

  @override
  String get stayInFrom => 'Check-in ab';

  @override
  String get stayOutBy => 'Check-out bis';

  @override
  String get stayCancelBy => 'Kostenlos stornierbar bis';

  @override
  String get phone => 'Telefon';

  @override
  String get stayLink => 'Buchungslink';

  @override
  String get stayNotes => 'Notizen: Safe-Code, Frühstück, Parken…';

  @override
  String get stayAdd => 'Hotel hinzufügen';

  @override
  String get notEntered => 'Nicht angegeben';

  @override
  String get staysTitle => 'Unterkünfte';

  @override
  String get stayHotel => 'Hotel';

  @override
  String get stayNoCity => 'Keine Stadt';

  @override
  String stayDocTitle(String name) {
    return 'Buchungsbestätigung · $name';
  }

  @override
  String get stayTransitNights => 'Nächte unterwegs';

  @override
  String get stayTransitNight => 'Nacht unterwegs';

  @override
  String get stayDeleteBody =>
      'Die zugehörige Ausgabe und die Dokumente bleiben.';

  @override
  String stayCovered(int n, int total) {
    return '$n von $total abgedeckt';
  }

  @override
  String stayMissing(String date) {
    return 'Keine Unterkunft in der Nacht: $date';
  }

  @override
  String get stayAddThisNight => '+ Hotel für diese Nacht';

  @override
  String get stayThisTransit => 'In dieser Nacht unterwegs';

  @override
  String stayDouble(String dates) {
    return 'Zwei Hotels in derselben Nacht: $dates. Prüfe, ob es eine Doppelbuchung ist.';
  }

  @override
  String get stayNone => 'Nichts';

  @override
  String stayNoneOn(String date) {
    return '$date, keine Unterkunft';
  }

  @override
  String get stayOnWay => 'Unterwegs';

  @override
  String get stayEmpty => 'Noch keine Hotels';

  @override
  String get stayEmptyHint =>
      'Füge jedes gebuchte Hotel hinzu: Daten, Adresse und Bestätigungsnummer. Es erscheint im Plan, auf der Karte und in den Ausgaben.';

  @override
  String get stayFirst => '+ Erstes Hotel';

  @override
  String get stayCheckIn => 'Check-in';

  @override
  String get stayCheckOut => 'Check-out';

  @override
  String get stayOpenMaps => 'In Maps öffnen';

  @override
  String get stayTapCopy => 'Bestätigung · zum Kopieren tippen';

  @override
  String get stayPrice => 'Preis';

  @override
  String stayCancelUntil(String date) {
    return 'Kostenlos stornierbar bis $date';
  }

  @override
  String get stayPayThere =>
      'Zahlung vor Ort. Sobald es bezahlt ist, kommt es zu den Ausgaben.';

  @override
  String get stayUpload => 'Bestätigung hochladen';

  @override
  String get stayBooking => 'Buchung';

  @override
  String get stayInExpenses => 'In den Ausgaben ✓';

  @override
  String get expNeedsAmount => 'Gib einen Betrag ein.';

  @override
  String get expOffline =>
      'Keine Verbindung. Die Ausgabe ist auf dem Handy und wird gespeichert, sobald du wieder online bist.';

  @override
  String get expSaveFailed =>
      'Die Ausgabe wurde nicht gespeichert. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get expDeleteFailed =>
      'Löschen fehlgeschlagen. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get expNew => 'Neue Ausgabe';

  @override
  String get expEdit => 'Ausgabe bearbeiten';

  @override
  String expRate(String currency, String rate, String home) {
    return 'Gespeicherter Kurs: 1 $currency = $rate $home';
  }

  @override
  String get expWhat => 'Wofür';

  @override
  String get expDescription => 'Beschreibung (optional)';

  @override
  String get expWhoPaid => 'Wer hat bezahlt';

  @override
  String get expWhen => 'Wann';

  @override
  String get expNoLink => 'Nicht mit dem Plan verknüpft';

  @override
  String get expShared => 'Gemeinsame Ausgabe';

  @override
  String get expSharedHint => 'Wird halbe-halbe geteilt';

  @override
  String get expPersonalHint => 'Privat: zählt nicht zwischen euch';

  @override
  String get add => 'Hinzufügen';

  @override
  String get expDeleteYes => 'Ja, löschen';

  @override
  String get expDelete => 'Ausgabe löschen';

  @override
  String get expNameFailed =>
      'Der Name wurde nicht gespeichert. Prüfe deine Verbindung.';

  @override
  String get expSummary => 'Übersicht';

  @override
  String get expWhoOwes => 'Wer schuldet wem';

  @override
  String get expNeedTwo => 'Dafür braucht es zwei Personen in der Reise.';

  @override
  String get expEven => 'Alles ausgeglichen 🎉';

  @override
  String get expSplitNote =>
      'Gemeinsame Ausgaben werden halbe-halbe geteilt. Private zählen nicht.';

  @override
  String expPersonalPart(String amount) {
    return 'davon $amount privat';
  }

  @override
  String get expByCategory => 'Nach Kategorie';

  @override
  String get expNoneYet => 'Noch keine Ausgaben.';

  @override
  String get expMyName => 'Mein Name in der Liste';

  @override
  String get expNameHint => 'Zum Beispiel: Alex';

  @override
  String get expPartner => 'Reisebegleitung';

  @override
  String get expTitle => 'Ausgaben';

  @override
  String get expSummaryButton => 'Übersicht';

  @override
  String get expOne => 'Ausgabe';

  @override
  String get expEmpty =>
      'Noch keine Ausgaben.\nTippe auf „Ausgabe“, um die erste hinzuzufügen.';

  @override
  String expTodayOn(String date) {
    return 'Heute · $date';
  }

  @override
  String expYesterdayOn(String date) {
    return 'Gestern · $date';
  }

  @override
  String get expTotal => 'Bisher insgesamt';

  @override
  String expCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Ausgaben',
      one: '1 Ausgabe',
    );
    return '$_temp0';
  }

  @override
  String get expPersonal => 'Privat';

  @override
  String get expWaiting =>
      'Auf dem Handy, wird gespeichert, sobald du online bist';

  @override
  String expPaidBy(String name) {
    return 'Bezahlt: $name';
  }

  @override
  String get notifTestSent => 'Gesendet! Schau auf dein Handy';

  @override
  String get notifTitle => 'Mitteilungen';

  @override
  String get notifTripFailed => 'Die Reise konnte nicht geladen werden';

  @override
  String get notifThisTrip => 'Countdown für diese Reise';

  @override
  String get notifPast => 'Schon vorbei';

  @override
  String get notifHint =>
      'Mitteilungen richten sich nach der Uhrzeit deines Handys und werden bei jedem Öffnen der App aktualisiert, auch wenn sich die Reisedaten geändert haben.';

  @override
  String get notifTest => 'Testmitteilung an mich senden';

  @override
  String get notifNextTrip => 'Nächste Reise';

  @override
  String get notifTrip => 'Die Reise';

  @override
  String notifDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tage',
      one: 'Tag',
    );
    return '$_temp0';
  }

  @override
  String get notifBlocked =>
      'Mitteilungen für diese App sind auf dem Handy ausgeschaltet.';

  @override
  String get notifTurnOn => 'Einschalten';

  @override
  String get notifChannel => 'Countdown';

  @override
  String get notifChannelHint =>
      'Erinnerungen eine Woche, 3 Tage und einen Tag vor der Reise sowie am Morgen der Abreise';

  @override
  String get notifMute => 'Diese Reise stummschalten';

  @override
  String get remWeek => 'Eine Woche vorher';

  @override
  String get remThreeDays => '3 Tage vorher';

  @override
  String get remDayBefore => 'Am Tag davor';

  @override
  String get remTripDay => 'Am Reisetag';

  @override
  String get remWeekWhat => 'Offene Aufgaben';

  @override
  String get remThreeDaysWhat => 'Stand beim Packen';

  @override
  String get remDayBeforeWhat => 'Wetter und Dokumente';

  @override
  String get remTripDayWhat => 'Der Plan für den Tag';

  @override
  String get remSkyClear => 'klarer Himmel';

  @override
  String get remSkyPartly => 'teils bewölkt';

  @override
  String get remSkyCloudy => 'bewölkt';

  @override
  String get remSkyFog => 'Nebel';

  @override
  String get remSkyDrizzle => 'Nieselregen';

  @override
  String get remSkyLightRain => 'leichter Regen';

  @override
  String get remSkyRain => 'Regen';

  @override
  String get remSkySnow => 'Schnee';

  @override
  String get remSkyStorm => 'Gewitter';

  @override
  String get remSkyMixed => 'wechselhaft';

  @override
  String get remOpenList => 'Liste öffnen';

  @override
  String get remOpenPacking => 'Packliste';

  @override
  String get remOpenStays => 'Unterkünfte';

  @override
  String get remOpenDocuments => 'Dokumente';

  @override
  String get remOpenToday => 'Plan für heute';

  @override
  String remWeekTitle(String place) {
    return '$place in einer Woche';
  }

  @override
  String remWeekTasks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Noch $n Aufgaben auf der Liste vor der Reise.',
      one: 'Noch 1 Aufgabe auf der Liste vor der Reise.',
      zero: 'Alle Aufgaben auf der Liste sind erledigt. Gut gemacht!',
    );
    return '$_temp0';
  }

  @override
  String get remWeekNoStay =>
      'Es gibt noch keine Unterkunft. Zeit, ein Hotel zu buchen.';

  @override
  String get remWeekOther => 'Zeit, vor der Reise alles Übrige zu erledigen.';

  @override
  String get remPackTitle => 'Noch 3 Tage bis zum Flug, Zeit zu packen';

  @override
  String get remPackAll => 'Alles auf deiner Liste ist eingepackt.';

  @override
  String remPackSome(int n, int total) {
    return 'Du hast $n von $total Sachen eingepackt.';
  }

  @override
  String get remPackOther => 'Zeit, den Koffer hervorzuholen.';

  @override
  String get remFlyTitle => 'Morgen geht der Flug!';

  @override
  String remFlyWeather(String place, int min, int max, String sky) {
    return '$place morgen: $min°–$max°, $sky.';
  }

  @override
  String get remFlyCheckDocs => 'Leg Reisepässe und Bordkarten griffbereit.';

  @override
  String remFlyDocs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n Dokumente sind unter „Dokumente“ gespeichert, auch ohne Empfang.',
      one: '1 Dokument ist unter „Dokumente“ gespeichert, auch ohne Empfang.',
      zero: 'Speichere Bordkarten und Reisepässe unter „Dokumente“.',
    );
    return '$_temp0';
  }

  @override
  String get remDayTitle => 'Heute ist es so weit';

  @override
  String remDayFirst(String name, String time) {
    return '$name um $time.';
  }

  @override
  String remDayCheckIn(String name) {
    return 'Check-in: $name.';
  }

  @override
  String remDayCheckInFrom(String name, String time) {
    return 'Check-in: $name, ab $time.';
  }

  @override
  String remDayThen(String name, String time) {
    return 'Danach: $name um $time.';
  }

  @override
  String get remDayOther => 'Gute Reise! Der Plan für heute wartet in der App.';

  @override
  String distMeters(int n) {
    return '$n m';
  }

  @override
  String distKm(String n) {
    return '$n km';
  }

  @override
  String get timelineTitle => 'Zeitleiste';

  @override
  String get timelineEmpty =>
      'Noch nichts geplant. Im Tab „Plan“ kannst du Dinge hinzufügen und ordnen.';

  @override
  String get timelineFreeDay => 'Freier Tag';

  @override
  String get timelineAnytime => 'Jederzeit';

  @override
  String timelineItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Einträge',
      one: '1 Eintrag',
    );
    return '$_temp0';
  }

  @override
  String get timelineDeletedPlace => 'Gelöschter Ort';

  @override
  String timelineWalk(int n, String distance) {
    return 'Ca. $n Min. zu Fuß · $distance';
  }

  @override
  String timelineTransit(int n, String distance) {
    return 'Ca. $n Min. mit Bus und Bahn · $distance';
  }

  @override
  String get timelineTight => ' · knapp';

  @override
  String timelineFree(String time) {
    return 'Freie Zeit: $time';
  }

  @override
  String get docPickFile => 'Wähle eine Datei.';

  @override
  String get docNeedsName => 'Gib dem Dokument einen Namen.';

  @override
  String get docUploadFailed =>
      'Hochladen fehlgeschlagen. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get docNew => 'Neues Dokument';

  @override
  String get docChoose => 'Datei auswählen';

  @override
  String get docTypes => 'PDF oder Bild, bis 20 MB';

  @override
  String get docReplace => 'zum Ersetzen erneut tippen';

  @override
  String get docName => 'Name des Dokuments, zum Beispiel: Hinflug';

  @override
  String get docType => 'Art';

  @override
  String get docWhichDay => 'Welcher Tag';

  @override
  String get docNoDate => 'Kein Datum';

  @override
  String get docOnPhone => 'Auf dem Handy gespeichert';

  @override
  String get docKeep => 'Auf dem Handy behalten';

  @override
  String get docOnPhoneHint => 'Öffnet sich ohne Empfang, auf allen Handys';

  @override
  String get docSensitive => 'Sensibles Dokument';

  @override
  String get docSensitiveHint => 'Verborgen, bis du auf „Anzeigen“ tippst';

  @override
  String get docUploading => 'Wird hochgeladen…';

  @override
  String get docUpload => 'Hochladen';

  @override
  String get docsTitle => 'Dokumente';

  @override
  String get docsEmpty =>
      'Bordkarten, Buchungsbestätigungen, Versicherung und Reisepässe an einem Ort.\nDu kannst jedes Dokument auf dem Handy behalten, auch ohne Empfang.';

  @override
  String get docOpenPass => 'Bordkarte öffnen';

  @override
  String get docOpenDoc => 'Dokument öffnen';

  @override
  String docProtected(String title) {
    return '$title · geschützt';
  }

  @override
  String get docOpensAfter => 'Öffnet sich nach deiner Bestätigung';

  @override
  String get docOpenFailed =>
      'Das Dokument konnte nicht geöffnet werden. Versuche es noch einmal.';

  @override
  String get docChangeFailed =>
      'Die Änderung wurde nicht gespeichert. Prüfe deine Verbindung.';

  @override
  String get docDeleteFailed =>
      'Löschen fehlgeschlagen. Prüfe deine Verbindung.';

  @override
  String get docShowSensitive => 'Sensibles Dokument · Anzeigen';

  @override
  String get open => 'Öffnen';

  @override
  String get docKept => 'Öffnet sich ohne Empfang';

  @override
  String get docKeeping => 'Wird auf allen Handys gespeichert…';

  @override
  String get docWillKeep => 'Wird auf allen Handys gespeichert';

  @override
  String get docDeleteForever => 'Endgültig löschen';

  @override
  String get docDelete => 'Dokument löschen';

  @override
  String get settingsPrivacy => 'Datenschutz und Konto';

  @override
  String get privacyPolicy => 'Datenschutzerklärung';

  @override
  String get privacyPolicyHint => 'Was gespeichert wird und wer es bekommt';

  @override
  String get deleteAccount => 'Konto löschen';

  @override
  String get deleteAccountHint => 'Dein Konto, deine Reisen und Dokumente';

  @override
  String get deleteAccountShared => 'Gemeinsame Reisen, die du organisierst';

  @override
  String deleteAccountPeople(int count) {
    return '$count Reisende';
  }

  @override
  String get deleteAccountKeepTrip => 'Geht ohne mich weiter';

  @override
  String get deleteAccountDropTrip => 'Für alle löschen';

  @override
  String get deleteAccountDropHint =>
      'Auch die anderen Reisenden verlieren sie endgültig';

  @override
  String deleteAccountHeir(String name) {
    return '$name übernimmt die Organisation';
  }

  @override
  String get deleteAccountChange => 'Ändern';

  @override
  String deleteAccountPickHeir(String trip) {
    return 'Wer organisiert $trip?';
  }

  @override
  String get deleteAccountGone => 'Wird endgültig gelöscht';

  @override
  String get deleteAccountGoneAccount => 'Dein Konto';

  @override
  String deleteAccountGoneTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Reisen, die nur dir gehören',
      one: '1 Reise, die nur dir gehört',
    );
    return '$_temp0';
  }

  @override
  String deleteAccountGoneDocuments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count von dir hochgeladene Dokumente',
      one: '1 von dir hochgeladenes Dokument',
    );
    return '$_temp0';
  }

  @override
  String get listComma => ', ';

  @override
  String get deleteAccountStays =>
      'Bleibt in gemeinsamen Reisen, ohne deinen Namen';

  @override
  String get deleteAccountStaysBody => 'Orte, Plan, Unterkünfte und Ausgaben';

  @override
  String get deleteAccountContinue => 'Weiter zum Löschen';

  @override
  String get deleteAccountTitle => 'Dein Konto löschen?';

  @override
  String get deleteAccountBody =>
      'Das passiert sofort und lässt sich nicht rückgängig machen.';

  @override
  String get deleteAccountForever => 'Endgültig löschen';

  @override
  String get deleteAccountBusy => 'Dein Konto wird gelöscht';

  @override
  String get deleteAccountDone => 'Dein Konto wurde gelöscht.';

  @override
  String get deleteAccountDoneApple =>
      'Dein Konto wurde gelöscht. Um die App auch aus deinem Apple Account zu entfernen: iPhone-Einstellungen, dein Name, Mit Apple anmelden.';

  @override
  String get deleteAccountFailed =>
      'Dein Konto wurde nicht vollständig gelöscht. Bitte versuche es noch einmal.';

  @override
  String get deleteAccountOutdated =>
      'Bei einer deiner Reisen haben sich die Reisenden geändert. Prüfe deine Auswahl und versuche es noch einmal.';

  @override
  String get travelerDeleted => 'Nicht mehr dabei';

  @override
  String get inviteHeading => 'Einladungen';

  @override
  String get inviteWaitingTitle => 'Du hast eine Einladung';

  @override
  String get inviteWaiting => 'Eine Reiseeinladung wartet';

  @override
  String get inviteOwnTrip => 'Oder starte deine eigene Reise';

  @override
  String get inviteLabel => 'Reiseeinladung';

  @override
  String inviteFrom(String name) {
    return 'Einladung von $name';
  }

  @override
  String inviteToTrip(String trip) {
    return 'Einladung zu $trip';
  }

  @override
  String get inviteJoin => 'Mitreisen';

  @override
  String get inviteJoinTrip => 'Mitreisen';

  @override
  String get inviteDecline => 'Nein, danke';

  @override
  String get inviteReport => 'Melden oder blockieren';

  @override
  String get inviteWhatOpens =>
      'Wenn du mitreist, kannst du Plan, Orte, Ausgaben und Dokumente sehen und bearbeiten.';

  @override
  String get inviteWhatTheySee =>
      'Die anderen Reisenden sehen deinen Namen und deine E-Mail-Adresse.';

  @override
  String get inviteBlockedThere =>
      'Bei dieser Reise ist jemand dabei, den du blockiert hast.';

  @override
  String inviteJoined(String trip) {
    return '$trip ist jetzt bei deinen Reisen';
  }

  @override
  String get inviteDeclined => 'Einladung abgelehnt';

  @override
  String travelersCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Reisende',
      one: '1 Person',
    );
    return '$_temp0';
  }

  @override
  String get travelerInviteWaits => 'Wartet auf eine Antwort';

  @override
  String get travelerInviteDeclined => 'Abgelehnt';

  @override
  String travelersInvitedAgain(String name) {
    return '$name ist wieder dabei, sobald die Einladung angenommen ist';
  }

  @override
  String get travelersYouBlocked =>
      'Du hast diese Person blockiert. Um sie einzuladen, hebe zuerst die Blockierung in den Einstellungen auf.';

  @override
  String reportName(String name) {
    return '$name melden';
  }

  @override
  String get reportContent => 'Das melden';

  @override
  String get reportTitle => 'Was stimmt nicht?';

  @override
  String get reportPrivate =>
      'Deine Meldung geht nur an das Tripalm-Team. Die anderen Reisenden sehen sie nicht.';

  @override
  String get reportSpam => 'Spam oder Betrug';

  @override
  String get reportHarassment => 'Belästigung oder Drohungen';

  @override
  String get reportOffensive => 'Sexuelle oder beleidigende Inhalte';

  @override
  String get reportImpersonation => 'Gibt sich als jemand anderes aus';

  @override
  String get reportOther => 'Etwas anderes';

  @override
  String get reportDetails => 'Weitere Details (optional)';

  @override
  String get reportSend => 'Meldung senden';

  @override
  String get reportFailed =>
      'Die Meldung wurde nicht gesendet. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get reportSent => 'Danke, deine Meldung wurde gesendet';

  @override
  String get reportSentBody =>
      'Wir sehen sie uns bald an. Inhalte, die gegen die Regeln verstoßen, werden entfernt, und wer dagegen verstößt, kann das Konto verlieren.';

  @override
  String get reportDone => 'Fertig';

  @override
  String get block => 'Blockieren';

  @override
  String blockName(String name) {
    return '$name blockieren';
  }

  @override
  String get blockNameHint => 'Keine neuen Einladungen zwischen euch';

  @override
  String blockTitle(String name) {
    return '$name blockieren?';
  }

  @override
  String get blockInvites =>
      'Keine neuen Einladungen zwischen euch, in beide Richtungen.';

  @override
  String get blockSilent => 'Die Person erfährt nichts davon.';

  @override
  String get blockTrips => 'Was ist mit euren gemeinsamen Reisen?';

  @override
  String get blockTripMine => 'Du organisierst sie';

  @override
  String blockTripOf(String name) {
    return '$name organisiert sie';
  }

  @override
  String blockRemove(String name) {
    return '$name entfernen';
  }

  @override
  String get blockKeep => 'Behalten';

  @override
  String get blockLeave => 'Verlassen';

  @override
  String get blockStay => 'Bleiben';

  @override
  String blockDone(String name) {
    return '$name ist blockiert';
  }

  @override
  String get blockedPeople => 'Blockierte Personen';

  @override
  String get blockedPeopleHint => 'Und wie du die Blockierung aufhebst';

  @override
  String get blockedNone =>
      'Du hast niemanden blockiert. Du kannst jemanden über eine Einladung oder über die Details in der Liste der Reisenden blockieren.';

  @override
  String blockedSince(String date) {
    return 'Blockiert seit $date';
  }

  @override
  String get unblock => 'Freigeben';

  @override
  String get terms => 'Nutzungsbedingungen';

  @override
  String get termsHint => 'Die Regeln der App';

  @override
  String get termsTitle => 'Ein paar Regeln,\nbevor es losgeht';

  @override
  String get termsKnown => 'Lade nur Leute ein, die du kennst.';

  @override
  String get termsRespect =>
      'Keine Belästigung, Drohungen, Hass oder sexuellen Inhalte.';

  @override
  String get termsOwn => 'Füge nur hinzu, was du teilen darfst.';

  @override
  String get termsReport =>
      'Du kannst Inhalte melden und Personen blockieren. Wer gegen die Regeln verstößt, kann das Konto verlieren.';

  @override
  String get termsAgree => 'Zustimmen und weiter';

  @override
  String termsAgreeNote(String button) {
    return 'Mit „$button“ stimmst du den Nutzungsbedingungen zu. Bitte lies auch die Datenschutzerklärung.';
  }
}
