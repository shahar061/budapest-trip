// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Our Trips';

  @override
  String get signInPitch =>
      'Every plan, place and expense of your trip, in your pocket. Even without signal.';

  @override
  String signInMissingConfig(String names) {
    return 'Build settings missing: $names';
  }

  @override
  String get signInApple => 'Continue with Apple';

  @override
  String get signInGoogle => 'Continue with Google';

  @override
  String get signInInvitedOnly => 'Only people invited to a trip can see it';

  @override
  String signInFailed(String message) {
    return 'Sign-in failed: $message';
  }

  @override
  String get tripsComing => 'Coming up';

  @override
  String get tripsPast => 'Past';

  @override
  String get newTrip => 'New trip';

  @override
  String get myAccount => 'My account';

  @override
  String get signOut => 'Sign out';

  @override
  String get photoCredit => 'Photo';

  @override
  String get anotherPhoto => 'Another photo';

  @override
  String get countdownNow => 'On the trip now';

  @override
  String countdownDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days to go',
      one: 'Leaving tomorrow',
    );
    return '$_temp0';
  }

  @override
  String get noTripsTitle => 'No trips here yet';

  @override
  String get noTripsBody =>
      'Planning to go somewhere? Create a trip and invite whoever\'s coming. Everything stays in sync for everyone.';

  @override
  String get waitingInviteTitle => 'Waiting for an invite?';

  @override
  String get waitingInviteBody =>
      'When someone invites the email you signed in with, the trip shows up here. Pull down to refresh.';

  @override
  String get tabToday => 'Schedule';

  @override
  String get tabPool => 'Places';

  @override
  String get tabMap => 'Map';

  @override
  String get tabMore => 'More';

  @override
  String get addToPool => 'Add to the pool';

  @override
  String get addLink => 'A TikTok, Instagram or article link';

  @override
  String get addPlace => 'A new place';

  @override
  String get offlineBanner =>
      'You\'re offline. Showing what\'s saved on the phone; new expenses are saved when you\'re back online.';

  @override
  String get moreChecklist => 'Before the trip';

  @override
  String get moreImports => 'Imports';

  @override
  String get moreStays => 'Stays';

  @override
  String get moreTimeline => 'Timeline';

  @override
  String get moreExpenses => 'Expenses';

  @override
  String get moreDocuments => 'Documents';

  @override
  String get moreNotifications => 'Notifications';

  @override
  String get moreSwitchTrip => 'Switch trip';

  @override
  String get settings => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageHint =>
      'Applies to the app and the website on all your devices.';

  @override
  String get settingsLanguageAuto => 'Like my device';

  @override
  String get settingsSaveFailed =>
      'Not saved to your account yet. It will retry when you\'re online.';

  @override
  String get deleteTrip => 'Delete trip';

  @override
  String get deleteTripHint => 'You can restore it for 30 days';

  @override
  String deleteTripTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteTripBody =>
      'It disappears for you and everyone invited to it. You can restore it from Recently deleted for 30 days. After that it\'s deleted for good, with its documents and videos.';

  @override
  String get leaveTrip => 'Leave trip';

  @override
  String get leaveTripHint => 'The trip stays for everyone else';

  @override
  String leaveTripTitle(String name) {
    return 'Leave $name?';
  }

  @override
  String get leaveTripBody =>
      'The trip stays as it is for everyone else. To come back, someone in the trip will need to invite you again.';

  @override
  String get cancel => 'Cancel';

  @override
  String get undo => 'Undo';

  @override
  String tripDeleted(String name) {
    return '\"$name\" was deleted';
  }

  @override
  String tripLeft(String name) {
    return 'You left \"$name\"';
  }

  @override
  String get tripRemoveFailed =>
      'That didn\'t work. Check your connection and try again.';

  @override
  String get recentlyDeleted => 'Recently deleted';

  @override
  String recentlyDeletedCount(int count) {
    return 'Recently deleted ($count)';
  }

  @override
  String get recentlyDeletedIntro =>
      'Trips you delete stay here for 30 days. Restoring brings the trip back for everyone in it, with everything it had.';

  @override
  String get recentlyDeletedEmpty =>
      'Nothing here. Deleted trips show up here for 30 days.';

  @override
  String get recentlyDeletedCreatorOnly =>
      'Only the person who created a trip sees it here and can restore it.';

  @override
  String get restore => 'Restore';

  @override
  String deletedAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Deleted $days days ago',
      one: 'Deleted yesterday',
      zero: 'Deleted today',
    );
    return '$_temp0';
  }

  @override
  String daysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String get tabHome => 'Trip';

  @override
  String get homeMorning => 'Good morning!';

  @override
  String get homeEvening => 'Good evening';

  @override
  String get homeSetOff => 'Off we go!';

  @override
  String homeDayIn(String day, String city) {
    return '$day in $city';
  }

  @override
  String homeDayOf(int n, int total) {
    return 'Day $n of $total';
  }

  @override
  String homeNowUntil(String time) {
    return 'Now · until $time';
  }

  @override
  String get homeNow => 'Now';

  @override
  String homeNextAt(String time) {
    return 'Up next · $time';
  }

  @override
  String homeFirstAt(String time) {
    return 'First stop · $time';
  }

  @override
  String get homeNextAnytime => 'Next on the list';

  @override
  String get homeAnytime => 'Any time';

  @override
  String homeMinutes(int n) {
    return '$n min';
  }

  @override
  String homeHours(String time) {
    return '$time h';
  }

  @override
  String homeLeft(String time) {
    return '$time left';
  }

  @override
  String homeIn(String time) {
    return 'In $time';
  }

  @override
  String homeWalk(int n) {
    return 'About $n min on foot';
  }

  @override
  String homeRide(int n) {
    return 'About $n min by transit';
  }

  @override
  String get homeNavigate => 'Directions';

  @override
  String homeNavigateTo(String place) {
    return 'Directions to $place';
  }

  @override
  String get homeDone => 'Done here';

  @override
  String homeMarkedDone(String stop) {
    return '\"$stop\" marked as done';
  }

  @override
  String get homeDetails => 'Details';

  @override
  String get homeLater => 'Later today';

  @override
  String get homeFullPlan => 'Full plan';

  @override
  String homeMoreStops(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'and $n more stops',
      one: 'and 1 more stop',
    );
    return '$_temp0';
  }

  @override
  String get homeDocsToday => 'Documents for today';

  @override
  String get homeAllDocs => 'All documents';

  @override
  String get homeSpentToday => 'Spent today';

  @override
  String get homeAddExpense => 'Add expense';

  @override
  String homeAbout(String amount) {
    return 'About $amount';
  }

  @override
  String get homeTonight => 'Tonight';

  @override
  String get homeNoHotel => 'No place to stay';

  @override
  String get homeAddHotel => 'Add a hotel';

  @override
  String get homeBackToHotel => 'Back to the hotel';

  @override
  String get homeCall => 'Call';

  @override
  String get homeDayDone => 'That\'s it for today';

  @override
  String get homeDayDoneHint => 'All of today\'s stops are behind you';

  @override
  String get homeFreeDay => 'A free day';

  @override
  String homeFreeDayHint(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n places are waiting in the pool',
      one: '1 place is waiting in the pool',
      zero: 'Add some places to the plan',
    );
    return '$_temp0';
  }

  @override
  String get homeOpenPool => 'Open the pool';

  @override
  String homeTomorrow(String day) {
    return 'Tomorrow, $day';
  }

  @override
  String get homeTomorrowFree => 'Tomorrow is still free';

  @override
  String get homeBefore => 'Before the trip';

  @override
  String get homeMissing => 'Still missing';

  @override
  String homeNoBed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n nights without a place to stay',
      one: '1 night without a place to stay',
    );
    return '$_temp0';
  }

  @override
  String homeEmptyDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days are still empty',
      one: '1 day is still empty',
    );
    return '$_temp0';
  }

  @override
  String get homeAdd => 'Add';

  @override
  String get homePlan => 'Plan';

  @override
  String get homePlannedDays => 'Days planned';

  @override
  String homeOf(int n, int total) {
    return '$n of $total';
  }

  @override
  String get homeToPlan => 'Open the plan';

  @override
  String get homeDocs => 'Documents';

  @override
  String homeDocsSaved(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n saved',
      zero: 'None yet',
    );
    return '$_temp0';
  }

  @override
  String homeOffline(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kept offline',
      zero: 'None kept offline',
    );
    return '$_temp0';
  }

  @override
  String get homeAfterTitle => 'What a trip!';

  @override
  String homeDaysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get homeStops => 'stops';

  @override
  String get homeDays => 'days';

  @override
  String get homeExpenses => 'expenses';

  @override
  String get homeSettle => 'Settle up';

  @override
  String homeOwes(String from, String to) {
    return '$from pays $to';
  }

  @override
  String get homeEven => 'You\'re even, nobody owes anything';

  @override
  String get homeSpentTotal => 'Spent in all';

  @override
  String get homeAllExpenses => 'All expenses';

  @override
  String get homeMissed => 'Didn\'t get to';

  @override
  String homeMissedHint(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n places stayed in the pool for next time',
      one: '1 place stayed in the pool for next time',
    );
    return '$_temp0';
  }

  @override
  String get homeWhereNext => 'Where to next?';

  @override
  String get homeStartList => 'Make a list for before the trip';

  @override
  String get homeAllTasksDone => 'All tasks are done';

  @override
  String get homeNextTask => 'Next task';

  @override
  String homeDue(String date) {
    return 'By $date';
  }

  @override
  String get homeTaskDone => 'Done';

  @override
  String get homeStart => 'Start';

  @override
  String get homeWholeList => 'Whole list';

  @override
  String get homeSaveFailed =>
      'That wasn\'t saved. Check your connection and try again.';

  @override
  String get noteFree => 'Free note';

  @override
  String get noteNew => 'New note';

  @override
  String get noteEdit => 'Edit note';

  @override
  String get noteText => 'What\'s the plan?';

  @override
  String get noteHint => 'For example: shopping downtown';

  @override
  String get noteDay => 'Which day?';

  @override
  String get noteWhen => 'When?';

  @override
  String get noteNoTime => 'No time';

  @override
  String get noteFrom => 'From';

  @override
  String get noteTo => 'Until (optional)';

  @override
  String get noteDetails => 'Details (optional)';

  @override
  String noteAdd(int day) {
    return 'Add to day $day';
  }

  @override
  String get noteSave => 'Save';

  @override
  String get noteSaving => 'Saving…';

  @override
  String get noteDelete => 'Delete';

  @override
  String get noteNeedsText => 'Write something first.';

  @override
  String get noteBadEnd => 'The end time must be after the start.';

  @override
  String get noteFailed =>
      'The note wasn\'t saved. Check your connection and try again.';

  @override
  String get noteDeleteFailed =>
      'The note wasn\'t deleted. Check your connection and try again.';

  @override
  String noteDayChip(int day, String date) {
    return 'Day $day · $date';
  }

  @override
  String get travelers => 'Travelers';

  @override
  String travelersOnTrip(int n) {
    return 'On the trip ($n)';
  }

  @override
  String get travelersInvited => 'Waiting to join';

  @override
  String get travelersFormer => 'Used to be on the trip';

  @override
  String travelerMe(String name) {
    return '$name (me)';
  }

  @override
  String get travelerNoName => 'No name';

  @override
  String get travelerOrganizer => 'Trip organizer';

  @override
  String get travelerCompanion => 'Can edit and invite';

  @override
  String get travelerInvitedByMail => 'Invited by email';

  @override
  String get travelerSince => 'Joined';

  @override
  String get travelerPaid => 'Paid';

  @override
  String get travelerTasks => 'Tasks';

  @override
  String get travelerRename => 'Change name on this trip';

  @override
  String get travelerRenameTitle => 'Which name to show?';

  @override
  String get travelerSave => 'Save';

  @override
  String get travelerHandOver => 'Make trip organizer';

  @override
  String travelerHandOverTitle(String name) {
    return 'Make $name the organizer?';
  }

  @override
  String get travelerHandOverBody =>
      'Only the organizer can remove travelers and delete the trip. You can\'t take the role back yourself.';

  @override
  String travelerHandedOver(String name) {
    return '$name is now the organizer';
  }

  @override
  String get travelerRemove => 'Remove from trip';

  @override
  String travelerRemoveTitle(String name) {
    return 'Remove $name from the trip?';
  }

  @override
  String travelerRemoveAccess(String name) {
    return 'The trip disappears from $name\'s phone, with no notification.';
  }

  @override
  String get travelerRemoveKeeps =>
      'Places, documents and expenses they added stay on the trip.';

  @override
  String travelerRemoveTasks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n open tasks become anyone\'s again.',
      one: 'One open task becomes anyone\'s again.',
    );
    return '$_temp0';
  }

  @override
  String get travelerOpenBalance => 'Open balance';

  @override
  String get travelerOpenBalanceHint =>
      'It stays in the expenses summary after removing.';

  @override
  String travelerRemoved(String name) {
    return '$name is no longer on the trip';
  }

  @override
  String get travelerBringBack => 'Bring back';

  @override
  String get travelerFormerHint => 'Their expenses and places are still here';

  @override
  String get travelerOnlyOrganizer =>
      'Only the trip\'s organizer can remove travelers.';

  @override
  String get travelerOrganizerLeaves =>
      'To leave the trip, first make someone else the organizer.';

  @override
  String get travelersAdd => 'Add travelers';

  @override
  String get travelersAddMail => 'Invite by email';

  @override
  String get travelersAddHint =>
      'The email they sign in with. Someone with an account joins at once; otherwise the invite waits for their first sign-in.';

  @override
  String get travelersAddTell =>
      'The app doesn\'t send an email, so let them know yourself.';

  @override
  String get travelersInvite => 'Invite';

  @override
  String get travelersBadMail => 'That doesn\'t look like an email address.';

  @override
  String get travelersAlready => 'That email is already on the trip.';

  @override
  String get travelersBlocked =>
      'The organizer removed this person, and only the organizer can bring them back.';

  @override
  String travelersJoined(String name) {
    return '$name is on the trip';
  }

  @override
  String get travelersInviteSaved => 'Invite saved';

  @override
  String get travelersInviteCanceled => 'Invite canceled';

  @override
  String get travelersFailed =>
      'That wasn\'t saved. Check your connection and try again.';

  @override
  String travelersSee(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n travelers, open the list',
      one: '1 traveler, open the list',
    );
    return '$_temp0';
  }

  @override
  String get tripGone => 'You no longer have access to this trip';

  @override
  String homeLeaveAt(String time) {
    return 'Leave at $time';
  }

  @override
  String get homeLeaveNow => 'Time to go';

  @override
  String homeWalkExact(int n) {
    return '$n min on foot';
  }

  @override
  String homeDriveExact(int n) {
    return '$n min by car';
  }

  @override
  String homeLines(int n, String lines) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Lines $lines',
      one: 'Line $lines',
    );
    return '$_temp0';
  }

  @override
  String get wxClear => 'Clear';

  @override
  String get wxPartly => 'Partly cloudy';

  @override
  String get wxCloudy => 'Cloudy';

  @override
  String get wxFog => 'Fog';

  @override
  String get wxRain => 'Rain';

  @override
  String get wxSnow => 'Snow';

  @override
  String get wxStorm => 'Thunderstorm';

  @override
  String wxFrom(String sky, String time) {
    return '$sky from $time';
  }

  @override
  String wxUntil(String sky, String time) {
    return '$sky until $time';
  }

  @override
  String wxBetween(String sky, String from, String to) {
    return '$sky from $from to $to';
  }

  @override
  String wxAtStop(String sky, int chance) {
    return '$sky during your visit, $chance% chance';
  }

  @override
  String wxDayNight(String max, String min) {
    return '$max by day, $min at night';
  }

  @override
  String get wxHours => 'By the hour';

  @override
  String get wxTitle => 'Weather';

  @override
  String get wxPlanned => 'Your plan';

  @override
  String wxSunset(String time) {
    return 'Sunset $time';
  }

  @override
  String wxWind(int speed) {
    return 'Wind up to $speed km/h';
  }

  @override
  String wxUpdated(String time) {
    return 'Updated $time';
  }

  @override
  String get wxForecast => 'The forecast';

  @override
  String get wxTomorrow => 'The forecast arrives tomorrow';

  @override
  String wxArrives(String date) {
    return 'The forecast arrives on $date';
  }

  @override
  String wxOnwards(String day) {
    return '$day onwards';
  }

  @override
  String get wxEstimate =>
      'More than a week ahead this is an estimate. It updates by itself.';

  @override
  String get wxMorning => 'In the morning';

  @override
  String get wxNoon => 'From noon';

  @override
  String get wxNoHours => 'There is no hourly forecast for this day yet.';

  @override
  String wxMoreDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more days in the plan',
      one: '1 more day in the plan',
    );
    return '$_temp0';
  }

  @override
  String get homeLate => 'Running late';

  @override
  String get lateTitle => 'Running late? Let\'s move the day';

  @override
  String lateHowLong(String stop) {
    return 'How much longer at \"$stop\"?';
  }

  @override
  String get lateHowMuch => 'How late will you be?';

  @override
  String get lateHour => '1 hour';

  @override
  String lateWas(String time) {
    return 'Was $time';
  }

  @override
  String get lateBooked => 'Has a ticket or document, keeps its time';

  @override
  String get lateSame => 'No change';

  @override
  String lateRoom(int n, String stop) {
    return 'You\'ll have $n min at \"$stop\".';
  }

  @override
  String lateLeave(String stop, String time) {
    return 'Leave for \"$stop\" at about $time.';
  }

  @override
  String lateMissed(String stop) {
    return 'You won\'t make it to \"$stop\" in time.';
  }

  @override
  String get lateMidnight =>
      'That pushes the day past midnight. Pick less time, or skip a stop.';

  @override
  String get lateNoDocs =>
      'Couldn\'t check which stops have tickets, so the day can\'t move right now.';

  @override
  String lateMove(String time) {
    return 'Move by $time';
  }

  @override
  String lateStay(String time) {
    return 'Stay $time longer';
  }

  @override
  String lateSkip(String stop) {
    return 'Skip \"$stop\"';
  }

  @override
  String lateMoved(String time) {
    return 'The day moved by $time';
  }

  @override
  String lateStayed(String time) {
    return 'Staying $time longer';
  }

  @override
  String lateSkipped(String stop) {
    return 'Skipped \"$stop\". It stays on the day without a time';
  }

  @override
  String get partMorning => 'Morning';

  @override
  String get partNoon => 'Afternoon';

  @override
  String get partEvening => 'Evening';

  @override
  String get partMorningHours => 'until 12:00';

  @override
  String get partNoonHours => '12:00 to 17:00';

  @override
  String get partEveningHours => 'from 17:00';

  @override
  String get partEmpty => 'Free. Drag a stop here or add a place';

  @override
  String get stopDrag => 'Drag to reorder';

  @override
  String get stopDetails => 'Place details and directions';

  @override
  String get stopPart => 'Part of the day';

  @override
  String get stopTime => 'Time';

  @override
  String get stopNoTime => 'No time';

  @override
  String get stopSetTime => 'Set a time';

  @override
  String get stopEarlier => '15 minutes earlier';

  @override
  String get stopLater => '15 minutes later';

  @override
  String get stopLength => 'How long';

  @override
  String get stopDay => 'Day';

  @override
  String get stopRemove => 'Remove from day';

  @override
  String get stopSave => 'Save';

  @override
  String get stopClose => 'Close';

  @override
  String stopSaved(String stop) {
    return '$stop was updated';
  }

  @override
  String stopMovedTo(String stop, String time) {
    return '$stop at $time';
  }

  @override
  String get stopOrdered => 'The order was updated';

  @override
  String stopMovedDay(String stop, int day) {
    return '$stop moved to day $day';
  }

  @override
  String stopRemoved(String stop) {
    return '$stop was removed from the day';
  }

  @override
  String stopRemovedInPool(String stop) {
    return '$stop was removed from the day and stays in the pool';
  }

  @override
  String get mapSearchHint => 'Search the map';

  @override
  String get mapClearSearch => 'Clear search';

  @override
  String get mapPickDay => 'Choose a day';

  @override
  String get mapWholePool => 'Whole pool';

  @override
  String mapDay(int day) {
    return 'Day $day';
  }

  @override
  String mapDayDate(int day, String date) {
    return 'Day $day · $date';
  }

  @override
  String mapShownCount(int shown, int total) {
    return '$shown of $total places';
  }

  @override
  String get mapShowAll => 'Clear';

  @override
  String get mapNoneInCategories =>
      'No places here in the categories you picked.';

  @override
  String get mapNoResults => 'No place like that in this trip.';

  @override
  String get mapNoLocation => 'No location';

  @override
  String addedBy(String name) {
    return 'Added by $name';
  }
}
